#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="$(terraform workspace show)"
VAR_FILE="environments/${WORKSPACE}.tfvars"

if [ "$WORKSPACE" = "default" ]; then
  echo "ERROR: Operating on the 'default' workspace is not allowed. Create or select an environment-specific workspace (e.g., terraform workspace new dev)." >&2
  exit 1
fi

if [ ! -f "$VAR_FILE" ]; then
  echo "ERROR: Variable file '$VAR_FILE' does not exist for the active workspace '$WORKSPACE'." >&2
  exit 1
fi

echo "Current workspace: '$WORKSPACE'."
echo "Using backend file: '$VAR_FILE'."

terraform destroy -var-file="$VAR_FILE" -auto-approve "$@"
