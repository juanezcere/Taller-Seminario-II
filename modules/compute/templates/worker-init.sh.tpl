#!/bin/bash
set -euxo pipefail

LOG_FILE="/var/log/k3s-worker-init.log"
exec > >(tee -a "$LOG_FILE") 2>&1

K3S_TOKEN="${k3s_token}"
K3S_VERSION="${k3s_version}"
MASTER_PRIVATE_IP="${master_private_ip}"
EFS_DNS_NAME="${efs_dns_name}"
EFS_MOUNT_PATH="/mnt/efs"

# IMDSv2: requiere token previo para leer metadata
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
PRIVATE_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-ipv4)
echo "PRIVATE_IP=$PRIVATE_IP MASTER_PRIVATE_IP=$MASTER_PRIVATE_IP"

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

# Espera ACOTADA a que el API server del master este disponible antes de unirse.
# Antes era un bucle infinito: si nunca respondia, el worker se quedaba colgado
# sin registrarse en el cluster. Ahora falla explicitamente tras el tiempo maximo.
API_READY=0
for i in $(seq 1 60); do
  if curl -sk --max-time 5 "https://$MASTER_PRIVATE_IP:6443" >/dev/null 2>&1; then
    API_READY=1
    break
  fi
  echo "Esperando API K3s en $MASTER_PRIVATE_IP:6443 ($i/60)..."
  sleep 10
done
if [ "$API_READY" -ne 1 ]; then
  echo "ERROR: API K3s no disponible en $MASTER_PRIVATE_IP:6443 tras la espera"
  exit 1
fi

# Monta el EFS por NFS directamente (sin aws-efs-csi-driver ni rol IAM) en el
# mismo punto de montaje que el master, para que el local-path-provisioner de
# K3s cree los volumenes persistentes de los PODs en el EFS compartido.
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

# Se fija --node-ip al IP privado de la instancia para evitar que k3s detecte
# una interfaz/IP incorrecta al unirse al cluster.
curl -sfL --retry 5 --retry-delay 5 https://get.k3s.io | env "$${INSTALL_FLAGS[@]}" \
  K3S_URL="https://$MASTER_PRIVATE_IP:6443" \
  K3S_TOKEN="$K3S_TOKEN" \
  sh -s - agent --node-ip "$PRIVATE_IP"
