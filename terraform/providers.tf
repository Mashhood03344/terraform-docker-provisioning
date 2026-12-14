provider "vault" {
  address          = "https://localhost:8200"
  ca_cert_file     = abspath("${path.module}/../vault/tls/ca.crt")
  skip_child_token = true

  auth_login {
    path = "auth/approle/login"

    parameters = {
      role_id   = var.vault_role_id
      secret_id = var.vault_secret_id
    }
  }
}

provider "docker" {
  host = "npipe:////./pipe/docker_engine"

  registry_auth {
    address = "registry-1.docker.io"

    username = tostring(
      ephemeral.vault_kv_secret_v2.dockerhub.data["username"]
    )

    password = tostring(
      ephemeral.vault_kv_secret_v2.dockerhub.data["token"]
    )
  }
}