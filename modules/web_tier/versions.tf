# Without this, Terraform would look for hashicorp/docker, which doesn't exist.
terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}
