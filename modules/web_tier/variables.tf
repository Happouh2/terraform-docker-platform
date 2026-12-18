variable "environment" {
  description = "The environment's name, like dev or staging. Every container name starts with it."
  type        = string
}

variable "web_count" {
  description = "How many web servers to run behind the front door."
  type        = number

  validation {
    condition     = var.web_count >= 1 && var.web_count <= 5
    error_message = "web_count must be between 1 and 5. This laptop lab has room for 5 at most."
  }
}

variable "port" {
  description = "The port on the host where the front door (load balancer) listens."
  type        = number
}

variable "image_id" {
  description = "The image ID to run, from a docker_image resource."
  type        = string
}
