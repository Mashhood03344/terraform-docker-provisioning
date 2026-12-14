# Terraform Docker Provisioning with Vault

## Overview

Elevate Labs DevOps Internship — Task 3: Infrastructure as Code (IaC) with Terraform.

This implementation provisions a local Docker image, container and dedicated network using Terraform. HashiCorp Vault centralizes registry credentials, while Terraform ephemeral variables and resources keep authentication inputs and retrieved secrets outside its persisted state and saved plans by design.

## Technology stack

| Component | Technology |
|---|---|
| Infrastructure as Code | Terraform 1.17.2 |
| Container runtime | Docker Engine 27.5.1 / Docker Desktop |
| Vault deployment | Docker Compose |
| Secret management | HashiCorp Vault 1.21.2, KV v2, Raft |
| Authentication | AppRole and TLS |
| Providers | HashiCorp Vault 5.14.0, kreuzwerker/docker 3.9.0 |

## Architecture

![Terraform and Vault architecture](docs/images/architecture.svg)

Vault is managed separately from the application infrastructure. Terraform authenticates to Vault using operator-supplied ephemeral AppRole inputs, retrieves registry credentials through an ephemeral KV v2 resource and passes them directly to the Docker provider. The application does not receive registry credentials.

## Documentation

| Document | Coverage |
|---|---|
| [Architecture](docs/architecture.md) | Components, configuration and deployment flow |
| [Secret management](docs/secret-management.md) | Authentication, access control and credential lifecycle |
| [Architectural decisions](docs/architectural-decisions.md) | Alternatives and trade-offs |
| [Verification](docs/verification.md) | Execution evidence and acceptance criteria |
| [Troubleshooting](docs/troubleshooting.md) | Issues encountered and resolutions |
| [Execution logs](docs/logs/) | Recorded infrastructure operations |
| [Screenshots](docs/images/) | Visual verification evidence |

## Quick start

Prerequisites: Terraform, Docker Desktop with Linux containers, Docker Compose, OpenSSL and an authorized Docker Hub token. Complete the Vault bootstrap described in [Architecture](docs/architecture.md) and [Secret management](docs/secret-management.md) before running Terraform.

```bash
terraform -chdir=terraform init
terraform -chdir=terraform validate
terraform -chdir=terraform plan
terraform -chdir=terraform apply
terraform -chdir=terraform state list
```

Supply valid AppRole inputs at the interactive prompts and review the plan before approval. Never commit credentials, TLS private keys, state or saved plans.
