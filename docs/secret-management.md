# Secret Management and Security

## Credential flow

The operator supplies AppRole authentication inputs at Terraform prompts. The Vault provider authenticates over TLS and retrieves Docker Hub credentials from the `vault_kv_secret_v2` ephemeral resource. The Docker provider consumes the credentials through its registry authentication configuration. Registry credentials are not injected into application environment variables or mounted inside the workload.

| Control | Configuration |
|---|---|
| Secret engine | KV v2 mounted at `registry/` |
| Secret name | `dockerhub` |
| Secret keys | `username`, `token` |
| ACL policy | `registry-read` |
| AppRole | `terraform-docker` |
| Token TTL / maximum | 15m / 30m |
| Secret ID TTL | 60m |
| Secret ID usage limit | Unlimited within its TTL |
| Vault provider | `skip_child_token = true` |

The registry token should have read-only permissions. The initial root token is reserved for bootstrap administration, not Terraform execution.

## Vault configuration

Initialize Vault with three Shamir shares and a threshold of two. Store unseal keys and administrative credentials securely outside the repository. Enable KV v2 at `registry`, create `dockerhub` with the two keys above, and enable AppRole at `approle/`.

Apply the ACL policy from [`registry-read.hcl`](../vault/policies/registry-read.hcl):

```hcl
path "registry/data/dockerhub" {
  capabilities = ["read"]
}
```

Create the role using the Vault UI console:

```text
write auth/approle/role/terraform-docker token_policies=registry-read token_ttl=15m token_max_ttl=30m secret_id_ttl=60m secret_id_num_uses=0 token_type=service
```

Retrieve the Role ID and generate a Secret ID through the authorized Vault console. Do not publish their outputs.

## Terraform credential handling

`ephemeral = true` excludes variable values from Terraform state and saved plans. `sensitive = true` redacts sensitive values from normal Terraform output. The conventional Vault data source is avoided because retrieved secret values can persist in state.

The Vault KV v2 ephemeral resource supplies registry credentials directly to the Docker provider. Disable verbose Terraform debug logging while handling credentials. Do not place secret values in command arguments, environment files, Git or application configuration.

Saved-plan application requires explicitly supplying ephemeral inputs again. This implementation uses interactive automatic-plan mode for apply, reviewing the fresh plan before approval.

## Evidence

![Vault initialization](images/03-vault-initialization-ui.png)
*Figure 1 — Vault initialization interface before credential generation.*

![Unsealed Vault](images/04-vault-unsealed-status.png)
*Figure 2 — Initialized and unsealed Vault.*

![KV v2 engine](images/05-vault-kv-secret-engine.png)
*Figure 3 — Registry secret engine.*

![Registry secret](images/06-vault-registry-secret.png)
*Figure 4 — Registry credential entry with values masked.*

![ACL policy](images/07-vault-registry-read-policy.png)
*Figure 5 — Registry read policy.*

![AppRole configuration](images/08a-vault-approle-authentication-method-configuration.png)
*Figure 6 — AppRole authentication method configuration.*

![Additional AppRole settings](images/08b-vault-approle-authentication-method-configuration.png)
*Figure 7 — Additional authentication method settings.*

![AppRole role](images/09-vault-approle-role-configuration.png)
*Figure 8 — Workload role and TTL configuration.*

## Security boundaries and limitations

Ephemeral handling is not equivalent to making a Docker Hub token short-lived. The token retains its own expiry and revocation lifecycle. AppRole credentials are operator-supplied; the Secret ID can be reused within its configured TTL. Runtime memory, provider diagnostics, swap and credential encoding are outside the scope of literal-value artifact checks. Vault intentionally persists its encrypted secret data. Docker daemon administrators remain trusted.
