#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="${WORKSPACE:-dev}"
BACKEND_FILE="environments/${WORKSPACE}.backend.hcl"

if [ ! -f "$BACKEND_FILE" ]; then
  echo "ERROR: Backend file '$BACKEND_FILE' does not exist for the active workspace '$WORKSPACE'." >&2
  exit 1
fi

echo "Initializing using backend file '$BACKEND_FILE'."

terraform init -backend-config="$BACKEND_FILE" "$@"

echo "Selecting or creating workspace '$WORKSPACE'."

terraform workspace select -or-create "$WORKSPACE"
