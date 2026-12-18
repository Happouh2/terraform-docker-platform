# Download the web server image once. Both environments use it.
resource "docker_image" "nginx" {
  name         = var.image
  keep_locally = true
}

# The dev environment, built from the web_tier module.
module "dev" {
  source      = "./modules/web_tier"
  environment = "dev"
  web_count   = var.dev_web_count
  port        = var.dev_port
  image_id    = docker_image.nginx.image_id
}

# The staging environment: the same module, different numbers.
module "staging" {
  source      = "./modules/web_tier"
  environment = "staging"
  web_count   = var.staging_web_count
  port        = var.staging_port
  image_id    = docker_image.nginx.image_id
}
