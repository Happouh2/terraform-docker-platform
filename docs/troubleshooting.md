# Troubleshooting

## Ticket 1: "dev-web-2 never answers anymore"

- Symptom: visits to dev only reached dev-web-1 and dev-web-3. One visit got a 504 Gateway Time-out.
- First look: docker ps showed no dev-web-2. docker events showed it was destroyed by hand in the last 30 minutes (Docker doesn't record who; on a cloud, the audit log would).
- Terraform's view: terraform plan said web[1] (dev-web-2) "will be created", 1 to add and nothing else. terraform plan -refresh-only confirmed it "has been deleted" outside Terraform. So this was drift, and the only drift.
- Why one error and then none: the front door asked Docker's DNS for each name every 5 seconds. The first visit after the removal went to the old address and timed out after 2 seconds. Once the name stopped resolving, the front door skipped web-2.
- Fix: terraform apply put dev-web-2 back from the code. Within 5 seconds the front door found it again.
- Proof: all three servers answered in turn, and terraform plan said No changes.
- Prevention: change dev only through Terraform. Running terraform plan on a schedule (or in a pipeline) would report drift like this before testers notice.

## Ticket 2: "Terraform says the state is locked"

- Symptom: every terraform plan or apply failed with "Error acquiring the state lock" (S3 412 PreconditionFailed).
- First look: the Lock Info box gave the lock ID, who held it, when, and the operation (an apply).
- Narrowing it down: pgrep showed no Terraform running on dockerlab, and the lock file terraform.tfstate.tflock was still in the bucket next to the state. The apply that held it had been killed (kill -9) while waiting for its yes, so it never took the lock down.
- Before touching it: confirmed nobody else was running Terraform (in a team: ask the person in Who, check the pipelines).
- Fix: terraform force-unlock with the lock ID.
- Proof: the .tflock file was gone and terraform plan said No changes. The killed apply never got a yes, so nothing had changed.
- Prevention: run applies from one place (a pipeline) so crashed runs are easy to spot, and never force-unlock a lock whose run might still be alive.
