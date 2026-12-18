output "url" {
  description = "The front door's address on dockerlab."
  value       = "http://localhost:${var.port}"
}

output "web_servers" {
  description = "The names of the web servers."
  value       = docker_container.web[*].name
}
