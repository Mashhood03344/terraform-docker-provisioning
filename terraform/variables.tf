variable "vault_role_id" {
  description = "AppRole identity for Terraform"
  type        = string
  ephemeral   = true
  nullable    = false
}

variable "vault_secret_id" {
  description = "AppRole authentication credential"
  type        = string
  sensitive   = true
  ephemeral   = true
  nullable    = false
}

variable "app_image" {
  description = "Immutable Node.js application image reference"
  type        = string

  default = "mashhood101/nodejs-demo-app@sha256:afb378493437167e0454fd3f2314c3f4df911ebe2102ec1306cfa1a273dd4a56"

  validation {
    condition     = can(regex("@sha256:[a-f0-9]{64}$", var.app_image))
    error_message = "The application image must be pinned to a SHA256 digest."
  }
}

variable "app_port" {
  description = "Local application port"
  type        = number
  default     = 8080
}