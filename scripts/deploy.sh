#!/usr/bin/env bash
# Despliega (o actualiza) n8n en el cluster K3s con el chart local helm/n8n,
# tomando endpoints y credenciales de los outputs de Terraform del workspace
# activo.
#
# Requisitos: terraform apply ya ejecutado, helm y kubectl instalados, y el
# kubeconfig descargado con el output `lens_kubeconfig_fetch_command`.
#
# Uso: ./scripts/deploy-n8n.sh [args adicionales para helm upgrade]
set -euo pipefail

WORKSPACE="$(terraform workspace show)"
MASTER_IP="$(terraform output -json masters_public_ip | jq -r '.[0]')"
KEY_PATH="environments/KP-SeminarioII.pem"
CONFIG_FILE="environments/${WORKSPACE}.kubeconfig.yaml"

if [ "$WORKSPACE" = "default" ]; then
  echo "ERROR: Operating on the 'default' workspace is not allowed. Create or select an environment-specific workspace (e.g., terraform workspace new dev)." >&2
  exit 1
fi

scp -P 22 -i "$KEY_PATH" \
  -o StrictHostKeyChecking=no \
  -o UserKnownHostsFile=/dev/null \
  "ec2-user@${MASTER_IP}:/etc/rancher/k3s/k3s.yaml" "$CONFIG_FILE" || {
    echo "ERROR: Failed to download kubeconfig from $MASTER_IP via SCP." >&2
    exit 1
  }

if [ ! -f "$CONFIG_FILE" ]; then
  echo "ERROR: Kubeconfig file '$CONFIG_FILE' does not exist." >&2
  exit 1
fi

for bin in helm kubectl; do
  command -v "$bin" >/dev/null || { echo "ERROR: '$bin' not found in the PATH." >&2; exit 1; }
done

NAMESPACE="${NAMESPACE:-n8n}"
RELEASE="${RELEASE:-n8n}"
SECRET_NAME="n8n-secrets"

tf_out() { terraform output -raw "$1"; }

echo "Workspace: $WORKSPACE | kubeconfig: $KUBECONFIG | namespace: $NAMESPACE"

export KUBECONFIG="$CONFIG_FILE"

kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -

# Credenciales en un Secret de Kubernetes (no en values ni en el historial de Helm).
kubectl -n "$NAMESPACE" create secret generic "$SECRET_NAME" \
  --from-literal=DB_POSTGRESDB_PASSWORD="$(tf_out rds_password)" \
  --from-literal=QUEUE_BULL_REDIS_PASSWORD="$(tf_out cache_password)" \
  --from-literal=N8N_ENCRYPTION_KEY="$(tf_out n8n_encryption_key)" \
  --dry-run=client -o yaml | kubectl apply -f -

# Hash del Secret: si las credenciales cambian, cambia la anotacion del POD y
# Kubernetes lo recrea; si no cambian, un nuevo deploy no reinicia nada.
SECRET_CHECKSUM="$(kubectl -n "$NAMESPACE" get secret "$SECRET_NAME" -o jsonpath='{.data}' | shasum -a 256 | cut -d' ' -f1)"

helm upgrade --install "$RELEASE" ./helm/n8n \
  --namespace "$NAMESPACE" \
  --set secretChecksum="$SECRET_CHECKSUM" \
  --set existingSecret="$SECRET_NAME" \
  --set publicHost="$MASTER_IP" \
  --set efs.server="$(tf_out efs_dns_name)" \
  --set postgres.host="$(tf_out rds_endpoint)" \
  --set postgres.port="$(tf_out rds_port)" \
  --set postgres.database="$(tf_out rds_database)" \
  --set postgres.user="$(tf_out rds_username)" \
  --set redis.host="$(tf_out cache_endpoint)" \
  --set redis.port="$(tf_out cache_port)" \
  --wait --timeout 10m \
  "$@"

echo
echo "n8n disponible en: http://$MASTER_IP:30678/"
