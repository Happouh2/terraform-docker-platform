#!/usr/bin/env bash
# Makes the "tfstate" bucket in the state store and turns on versioning,
# so every old copy of the state file is kept. Safe to run twice.
set -euo pipefail
source ~/.tf-state-store.env

docker exec tf-state-store rc alias set local http://localhost:9000 tfadmin "$AWS_SECRET_ACCESS_KEY" >/dev/null
if docker exec tf-state-store rc bucket list local | grep -q tfstate; then
  echo "Bucket tfstate is already there."
else
  docker exec tf-state-store rc bucket create local/tfstate
fi
docker exec tf-state-store rc bucket version enable local/tfstate
docker exec tf-state-store rc bucket list local
