#!/bin/bash
set -euxo pipefail

LOG_FILE="/var/log/k3s-master-init.log"
exec > >(tee -a "$LOG_FILE") 2>&1

K3S_TOKEN="${k3s_token}"
K3S_VERSION="${k3s_version}"
EFS_DNS_NAME="${efs_dns_name}"
EFS_MOUNT_PATH="/mnt/efs"

# IMDSv2: requiere token previo para leer metadata
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
PRIVATE_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-ipv4)
PUBLIC_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-ipv4)
echo "PRIVATE_IP=$PRIVATE_IP PUBLIC_IP=$PUBLIC_IP"

dnf install -y nfs-utils chrony
mkdir -p "$EFS_MOUNT_PATH"

timedatectl set-ntp true
systemctl enable --now chronyd
systemctl restart chronyd
chronyc makestep

INSTALL_FLAGS=()
if [ -n "$K3S_VERSION" ]; then
  INSTALL_FLAGS+=("INSTALL_K3S_VERSION=$K3S_VERSION")
fi

# --node-ip fija el IP interno que anuncia el server, y --tls-san agrega la IP
# publica al certificado del API server para que Lens (u otro cliente externo)
# pueda conectarse sin errores de validacion TLS.
# NOTA: NO se usa --node-external-ip. Anunciar la IP publica del master hacia
# los workers (que viven en subnet privada) rompia la comunicacion interna del
# cluster/flannel; el API y el trafico interno deben ir por el IP privado.
curl -sfL https://get.k3s.io | env "$${INSTALL_FLAGS[@]}" sh -s - server \
  --token "$K3S_TOKEN" \
  --write-kubeconfig-mode 644 \
  --bind-address 0.0.0.0 \
  --node-ip "$PRIVATE_IP" \
  --tls-san "$PUBLIC_IP" \
  --disable traefik

export KUBECONFIG=/etc/rancher/k3s/k3s.yaml

until [ -f "$KUBECONFIG" ] && kubectl get nodes >/dev/null 2>&1; do
  sleep 5
done

# Monta el EFS por NFS directamente (sin el driver aws-efs-csi-driver, que
# requeriria un rol IAM en la instancia no disponible en esta cuenta
# corporativa) y lo deja listo para que el local-path-provisioner de K3s
# almacene ahi los volumenes persistentes de los PODs.
# El fallo del montaje no es fatal: se registra y continua.
for i in $(seq 1 30); do
  if getent hosts "$EFS_DNS_NAME" >/dev/null 2>&1 && \
     mount -t nfs4 -o nfsvers=4.1 "$EFS_DNS_NAME:/" "$EFS_MOUNT_PATH"; then
    grep -q "$EFS_MOUNT_PATH" /etc/fstab || \
      echo "$EFS_DNS_NAME:/ $EFS_MOUNT_PATH nfs4 nfsvers=4.1,_netdev 0 0" >> /etc/fstab
    break
  fi
  echo "Esperando montaje EFS ($i/30)..."
  sleep 5
done

until kubectl get configmap local-path-config -n kube-system >/dev/null 2>&1; do
  sleep 3
done

# K3s ya trae instalado el local-path-provisioner (storage class "local-path",
# marcada como default). Se reconfigura para que los volumenes persistentes
# de los PODs se almacenen en el EFS montado por NFS en vez del disco local,
# evitando asi el driver aws-efs-csi-driver y el rol IAM que este requeriria.
kubectl patch configmap local-path-config -n kube-system --type merge -p \
  "{\"data\":{\"config.json\":\"{\\\"nodePathMap\\\":[{\\\"node\\\":\\\"DEFAULT_PATH_FOR_NON_LISTED_NODES\\\",\\\"paths\\\":[\\\"$EFS_MOUNT_PATH\\\"]}]}\"}}"

kubectl rollout restart deployment local-path-provisioner -n kube-system

touch /var/log/k3s-bootstrap-complete
