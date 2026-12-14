# Infrastructure Verification

## Evidence index

The following evidence was collected during implementation. Consult the linked logs and screenshots for actual results; the acceptance criteria describe the intended checks rather than a forensic security guarantee.

| Verification | Acceptance criteria | Evidence |
|---|---|---|
| Initialization | Providers installed; configuration valid | [Initialization log](logs/02-terraform-initialization.log) |
| Planning | Intended resource actions reviewed | [Plan log](logs/03-terraform-plan.log) |
| Provisioning | Image, container and network created | [Apply log](logs/04-terraform-apply.log) |
| Private image authentication | Private image pulled through Vault-backed provider authentication | [Private image evidence](images/13-private-image-pull-verification.png) |
| Functional verification | Expected application endpoints respond | [Infrastructure log](logs/05-infrastructure-verification.log) |
| State inspection | Three managed Docker resources; no persistent ephemeral resource | [State evidence](images/15-terraform-state-verification.png) |
| Credential non-persistence | No literal matches for supplied credentials in inspected artifacts | [Security log](logs/06-security-verification.log) |
| Vault persistence and recovery | Data retained after restart and manual unseal | [Infrastructure log](logs/05-infrastructure-verification.log) |
| Idempotency | Final plan reports no changes | [Idempotency log](logs/07-terraform-idempotency.log) |

## Provisioning evidence

![Terraform initialization](images/10-terraform-provider-initialization.png)
*Figure 1 — Provider initialization and configuration validation.*

See the two Terraform infrastructure plan screenshots in the [screenshot directory](images/) and the [plan execution log](logs/03-terraform-plan.log) for the reviewed resource actions.

![Terraform apply](images/12-terraform-infrastructure-apply.png)
*Figure 2 — Terraform provisioning and ephemeral resource lifecycle.*

![Private image pull](images/13-private-image-pull-verification.png)
*Figure 3 — Private registry image pull and Docker resource evidence.*

The private Python/Gunicorn image was used to demonstrate authenticated image provisioning. The original Node.js image was selected for the final functional deployment after identifying the port mismatch.

## Functional and state evidence

![Functional verification](images/14-application-functional-verification.png)
*Figure 4 — Application HTTP endpoint verification.*

![Browser verification](images/20-application-browser-verification.png)
*Figure 5 — Application accessibility from a local browser.*

![State inspection](images/15-terraform-state-verification.png)
*Figure 6 — Terraform-managed resource inventory.*

## Security and recovery evidence

![Credential non-persistence](images/16-credential-non-persistence-verification.png)
*Figure 7 — Literal credential matching against inspected artifacts.*

The verification checks supplied credential values against Terraform state files, saved-plan archive entries and Docker container inspection output. It does not prove absence from encoded representations, memory, swap, browser storage or every possible diagnostic artifact. Results apply only to values and artifacts actually inspected.

![Vault persistence](images/17a-vault-persistence-verification.png)
*Figure 8 — Vault restart and persistence evidence.*

![Vault recovery](images/17b-vault-persistence-verification.png)
*Figure 9 — Additional Vault persistence and recovery evidence.*

![Idempotency](images/18-terraform-idempotency-verification.png)
*Figure 10 — Final Terraform convergence check.*
