# Terraform platform: two environments from one module, with locked remote state

I used Terraform to build two environments from one reusable module, kept the state in an S3-style bucket with locking, and used plan to find and fix drift.

Runs on Docker on one Ubuntu VM (dockerlab) on Multipass on a Windows PC. Cost: $0.

## What I built

- A module, modules/web_tier, that builds one environment: a private Docker network, 1 to 5 nginx web servers (count, with a validation rule) and an nginx load balancer whose config is generated with templatefile.
- dev (3 web servers, port 8090) and staging (1 web server, port 8091) from the same module, with numbers from variables and terraform.tfvars.
- Outputs for each environment's address and server names.
- Remote state in an S3 backend with use_lockfile (no DynamoDB) and bucket versioning, on RustFS, an S3-compatible store. The store is built by its own small Terraform project in bootstrap/.
- The store's credentials come from environment variables, never from files in Git.
- Provider versions pinned, with the .terraform.lock.hcl files committed.
- A GitHub Actions pipeline that runs terraform fmt -check and terraform validate on every push and pull request, with actions pinned to commit SHAs.

## How to run it

On a Linux machine with Docker and Terraform 1.14 or newer:

    # 1. The state store (once)
    cat > ~/.tf-state-store.env <<'ENV'
    export AWS_ACCESS_KEY_ID=tfadmin
    export AWS_SECRET_ACCESS_KEY=CHANGE-ME-TO-A-LONG-RANDOM-PASSWORD
    export TF_VAR_state_store_password=$AWS_SECRET_ACCESS_KEY
    ENV
    chmod 600 ~/.tf-state-store.env && source ~/.tf-state-store.env
    (cd bootstrap && terraform init && terraform apply)
    ./scripts/make-state-bucket.sh

    # 2. The environments
    cp terraform.tfvars.example terraform.tfvars
    terraform init
    terraform plan
    terraform apply

Then open http://localhost:8090 (dev) and http://localhost:8091 (staging). More in docs/runbook.md, and the picture is in docs/architecture.md.

## Tickets I worked

1. "dev-web-2 never answers anymore": a container removed by hand. terraform plan showed exactly one container to create, plan -refresh-only confirmed it was deleted outside Terraform, and apply put it back.
2. "Terraform says the state is locked": a crashed apply left its lock file in the bucket. I confirmed no run was alive, then used terraform force-unlock with the lock ID.

Full write-ups in docs/troubleshooting.md.

## Screenshots

1. The first plan: screenshots/01-first-plan.png
2. Dev built, with outputs and the load balancer taking turns: screenshots/02-apply-outputs.png
3. Scaling to 3 servers, the plan: screenshots/03-scale-plan.png
4. The state: screenshots/04-state-list.png
5. Ticket 1, drift found by plan: screenshots/05-ticket-drift.png
6. Ticket 1 fixed: screenshots/06-ticket-drift-fixed.png
7. The state file in the bucket: screenshots/07-remote-state.png
8. Ticket 2, state locked: screenshots/08-ticket-state-locked.png
9. Ticket 2 fixed: screenshots/09-ticket-unlocked.png
10. Destroy and rebuild: screenshots/10-destroy-rebuild.png

## Related projects

- monitoring-platform and linux-admin-ansible: the same lab, watched with Prometheus and managed with Ansible.
- On AWS, the same backend works by deleting the RustFS lines in backend.tf.
