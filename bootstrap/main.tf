# The state store: a small S3-style storage server (RustFS) where the main
# project keeps its state file. It has its own tiny state, kept right here,
# because the store can't hold the state of the thing that creates it.

terraform {
  required_version = ">= 1.14.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
  }
}

provider "docker" {}

variable "state_store_password" {
  description = "The store's admin password. Comes from TF_VAR_state_store_password, never from a file in Git."
  type        = string
  sensitive   = true
}

resource "docker_image" "rustfs" {
  name         = "rustfs/rustfs:1.0.7"
  keep_locally = true
}

# A named volume, so the state survives if the container is replaced.
resource "docker_volume" "state" {
  name = "tf-state-data"
}

resource "docker_container" "state_store" {
  name    = "tf-state-store"
  image   = docker_image.rustfs.image_id
  restart = "unless-stopped"

  env = [
    "RUSTFS_ACCESS_KEY=tfadmin",
    "RUSTFS_SECRET_KEY=${var.state_store_password}",
  ]

  # The storage door only answers on dockerlab itself.
  ports {
    internal = 9000
    external = 9000
    ip       = "127.0.0.1"
  }

  # The web console, so you can look inside from your Windows browser.
  ports {
    internal = 9001
    external = 9001
  }

  volumes {
    volume_name    = docker_volume.state.name
    container_path = "/data"
  }
}

output "state_store_console" {
  value = "http://10.97.0.41:9001/rustfs/console/ (user tfadmin)"
}
