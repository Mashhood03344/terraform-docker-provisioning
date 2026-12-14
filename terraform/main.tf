resource "docker_network" "app" {
  name   = "terraform-nodejs-network"
  driver = "bridge"
}

resource "docker_image" "app" {
  name         = var.app_image
  keep_locally = false
}

resource "docker_container" "app" {
  name  = "terraform-nodejs-app"
  image = docker_image.app.image_id

  restart = "unless-stopped"

  ports {
    internal = 3000
    external = var.app_port
    ip       = "127.0.0.1"
  }

  networks_advanced {
    name = docker_network.app.name
  }

  security_opts = ["no-new-privileges:true"]
}