output "dev_url" {
  description = "Open this to reach dev."
  value       = module.dev.url
}

output "dev_web_servers" {
  description = "The names of dev's web servers."
  value       = module.dev.web_servers
}

output "staging_url" {
  description = "Open this to reach staging."
  value       = module.staging.url
}
