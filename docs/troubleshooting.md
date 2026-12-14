# Troubleshooting and Operational Lessons

| Symptom | Cause or diagnosis | Resolution |
|---|---|---|
| Certificate signing failed | Certificate extensions file missing | Create the extensions file and repeat signing; verify the CA chain and SANs |
| Vault restart loop; `vault.db: permission denied` | Raft data directory not writable by the Vault service user | Initialize ownership of the dedicated volume; retain restrictive permissions |
| Read-only configuration ownership warnings | Image entrypoint attempted ownership changes on read-only mounts | Set `SKIP_CHOWN=true` |
| IPC_LOCK warning | Entrypoint attempted capability setup despite disabled mlock | Set `SKIP_SETCAP=true`; retain Raft-compatible mlock configuration |
| AppRole login HTTP 400 | Invalid Role ID or Secret ID; expiry was a possible cause | Retrieve the correct Role ID and generate a fresh Secret ID |
| Image reference validation failed | Git commit SHA tag was supplied instead of a registry digest | Use a verified SHA256 image digest |
| Saved-plan apply rejected ephemeral inputs | Required ephemeral values were absent during apply | Use interactive `terraform apply` and review its regenerated plan |
| Application inaccessible after private image provisioning | Gunicorn listened on 5000, while container port mapping targeted 3000 | Select the original Node.js image for the final deployment |
| Credential verification could not locate artifacts | PowerShell was opened outside the repository root | Set the working directory, require the expected files and rerun checks with actual credential values |

## Storage ownership correction

The dedicated Vault volume was initialized using a temporary root container, rather than running the Vault server as root or allowing world-writable storage.

```bash
MSYS_NO_PATHCONV=1 docker run --rm \
  --user 0:0 --entrypoint sh \
  -v terraform-docker-vault-data:/vault/data \
  hashicorp/vault:1.21.2 \
  -c 'chown -R vault:vault /vault/data && chmod 700 /vault/data'
```

Run storage initialization with Vault stopped. Do not modify unrelated volumes.

## Engineering lessons

- Successful infrastructure provisioning does not establish application readiness; verify the actual listening port and HTTP behavior.
- Sensitive values and ephemeral values have different persistence properties.
- A secret manager does not automatically provide a trusted workload identity.
- A verification procedure must fail or report incomplete coverage when expected artifacts are unavailable.
- Operational simplicity and security exposure must be assessed together when selecting an authentication architecture.
