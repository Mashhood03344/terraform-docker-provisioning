# Infrastructure Architecture

## Objective

Provision a local Docker workload declaratively while separating registry authentication from application runtime configuration.

![Infrastructure architecture](images/architecture.svg)

## Component design

| Component | Responsibility |
|---|---|
| Docker Compose | Bootstrap and manage Vault independently |
| Vault server | Authenticate clients and serve registry credentials over HTTPS |
| Named volume | Persist Vault's encrypted single-node Raft data |
| Terraform Vault provider | Authenticate through AppRole and open the ephemeral KV v2 resource |
| Terraform Docker provider | Pull an immutable image and manage Docker resources |
| Docker Engine | Run the application container on a dedicated bridge network |

Vault publishes `127.0.0.1:8200`; the application publishes `127.0.0.1:8080` to container port `3000` in the final Node.js configuration. The Vault cluster port is not published. The application uses `unless-stopped` restart policy and `no-new-privileges:true`.

## Bootstrap and execution

1. Generate a local CA and a separate CA-signed Vault server certificate with SANs for `localhost`, `vault` and `127.0.0.1`. Place the server certificate, server key and CA certificate under `vault/tls/`. Keep the CA private key off the container and all private keys outside version control.
2. Prepare the dedicated Raft volume with ownership appropriate for the Vault image's `vault` user. The `/vault/data` directory must be writable by that user. See [troubleshooting](troubleshooting.md).
3. Validate and start the Compose service using the commands below. Initialize Vault through its UI, securely retain the generated unseal material and unseal it before configuring authentication.
4. Configure KV v2 and AppRole as described in [secret management](secret-management.md).
5. Initialize, validate, plan and apply Terraform from the repository root. Review the immutable application reference and intended resource operations before approval.

```bash
docker compose -f vault/compose.yaml config --quiet
docker compose -f vault/compose.yaml up -d
docker exec terraform-docker-vault vault status
terraform -chdir=terraform init
terraform -chdir=terraform validate
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

## Resource lifecycle

| Terraform resource | Function |
|---|---|
| `docker_network.app` | Dedicated bridge network |
| `docker_image.app` | Image pinned by SHA256 digest |
| `docker_container.app` | Local application container |
| `ephemeral.vault_kv_secret_v2.dockerhub` | Execution-time secret retrieval; not a persistent managed resource |

Terraform manages application infrastructure, while Vault has a separate lifecycle. This avoids making the application runtime dependent on Vault availability after the image has been pulled.

## Deployment evidence

![TLS verification](images/01-vault-tls-verification.png)
*Figure 1 — Certificate trust, SAN and Git exclusion verification.*

![Vault deployment](images/02-vault-container-deployment.png)
*Figure 2 — Vault deployment and persistent storage configuration.*

## Limitations

The deployment is local, single-node and operator-driven. Raft persistence is not high availability. Shamir sealing requires manual unsealing following a Vault restart. The local CA is not an enterprise PKI. Docker Desktop host permissions and swap behavior constrain production-equivalent hardening.
