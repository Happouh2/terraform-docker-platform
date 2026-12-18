# Runbook: terraform-docker-platform

## What runs where

- Everything runs as Docker containers on dockerlab, built by Terraform with the kreuzwerker/docker provider.
- dev: dev-net, dev-web-1 to dev-web-3, and the front door dev-lb on port 8090.
- staging: staging-net, staging-web-1, and the front door staging-lb on port 8091.
- Both come from one module, modules/web_tier. The numbers are in terraform.tfvars (copy of terraform.tfvars.example).
- The state lives in the tfstate bucket of the state store (tf-state-store, RustFS, ports 9000 on dockerlab only and 9001 for the console), with a lock file and versioning. The store is built by the bootstrap folder, which keeps its own local state.
- The store's key and password are in ~/.tf-state-store.env on dockerlab (chmod 600), loaded by ~/.bashrc. Never in Git.

## Everyday commands

- See what would change: terraform plan
- Change something: edit the code or terraform.tfvars, terraform plan, then terraform apply
- After adding a module or changing the backend: terraform init
- What exists: terraform state list, terraform output

## After a restart

The containers come back by themselves (restart unless-stopped). Check with terraform plan: it should say No changes.

## Quick checks

- "Error acquiring the state lock": make sure no Terraform run is alive (pgrep -a -x terraform, ask the person in Who), then terraform force-unlock LOCK-ID.
- A plan wants to create something you didn't change: someone removed it by hand (drift). terraform plan -refresh-only shows what changed outside Terraform. terraform apply puts it back.
- "No valid credential sources found" or 403 from the store: the env file isn't loaded. source ~/.tf-state-store.env
- Connection refused on localhost:9000: the store isn't running. docker start tf-state-store
