output "container_name" {
  description = "Provisioned application container"
  value       = docker_container.app.name
}

output "application_url" {
  description = "Local application endpoint"
  value       = "http://127.0.0.1:${var.app_port}"
}

output "image_reference" {
  description = "Immutable application image reference"
  value       = docker_image.app.name
}

output "network_name" {
  description = "Application Docker network"
  value       = docker_network.app.name
}