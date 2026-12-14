# Architectural Decision Records

## ADR-01 — Vault-backed registry authentication

**Status:** Selected.

Use Vault KV v2 and Terraform ephemeral retrieval instead of embedding Docker Hub credentials in Terraform variables files or application environment variables. This centralizes credential rotation, limits access through an ACL policy and separates provisioning credentials from runtime configuration.

## ADR-02 — Operator-driven AppRole authentication

**Status:** Selected for the local environment.

| Alternative | Evaluation |
|---|---|
| Direct credential prompts | Simple, but lacks centralized secret storage and policy enforcement |
| AppRole | Local, short-lived authentication; accepts a manual bootstrap step |
| TLS client authentication | Removes prompts but introduces persistent client key management |
| GitHub OIDC with self-hosted runner | Strong workload identity, but introduces runner execution risk on a public repository |
| Hosted runner with private tunnel and SSH | Avoids persistent runner but introduces remote connectivity, execution authorization and additional trust boundaries |
| Kubernetes ServiceAccount | Appropriate for in-cluster workloads, not native to standalone Docker |
| Docker Swarm | Provides encrypted secret distribution and node identity, not equivalent workload identity |
| SPIFFE/SPIRE | Provides workload identity but requires additional attestation and trust infrastructure |

AppRole was retained because the Terraform state and target infrastructure are local, and there is no existing trusted workload identity issuer. Avoiding a manual prompt did not justify introducing remote execution or an additional identity platform. The Secret Zero problem remains an explicit design limitation.

## ADR-03 — Independent Vault lifecycle

**Status:** Selected.

Vault is bootstrapped with Docker Compose and kept outside the Terraform application resource graph. This avoids a circular dependency between Vault availability and Terraform provider authentication. Single-node Raft persistence and manual Shamir unsealing are acceptable for this local implementation, not an HA design.

## ADR-04 — Immutable images and local exposure

**Status:** Selected.

Pin application images to SHA256 digests, rather than mutable tags or Git commit tags. Publish Vault and application endpoints only on loopback. Use a dedicated bridge network and a container restart policy. Registry credentials are required for authorized pulls, not normal application restarts.

## ADR-05 — Interactive plan approval

**Status:** Selected.

Use `terraform plan` for inspection and `terraform apply` in automatic-plan mode with fresh interactive ephemeral credentials. This avoids persistent bootstrap inputs but means the applied plan is regenerated and must be reviewed again rather than being the exact previously saved plan.
