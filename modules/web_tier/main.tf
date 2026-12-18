# A private network just for this environment.
resource "docker_network" "this" {
  name = "${var.environment}-net"
}

# The web servers. count makes web_count copies: web-1, web-2, ...
resource "docker_container" "web" {
  count   = var.web_count
  name    = "${var.environment}-web-${count.index + 1}"
  image   = var.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.this.id
  }

  # Each server says its own name, so you can see who answered.
  upload {
    file    = "/usr/share/nginx/html/index.html"
    content = "Hello from ${var.environment}-web-${count.index + 1} (environment: ${var.environment})\n"
  }

  labels {
    label = "managed-by"
    value = "terraform"
  }
}

# The front door: one nginx that sends each visit to the next web server.
resource "docker_container" "lb" {
  name    = "${var.environment}-lb"
  image   = var.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.this.id
  }

  ports {
    internal = 80
    external = var.port
  }

  # The settings file is written from a template, with the web servers' names filled in.
  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/lb.conf.tftpl", {
      servers = docker_container.web[*].name
    })
  }

  labels {
    label = "managed-by"
    value = "terraform"
  }
}
