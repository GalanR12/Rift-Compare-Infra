output "container_registry_name" {
  description = "Name of the development container registry."
  value       = module.container_registry.name
}

output "container_registry_login_server" {
  description = "Login server used by container clients."
  value       = module.container_registry.login_server
}

output "container_registry_resource_id" {
  description = "Azure resource ID of the development container registry."
  value       = module.container_registry.resource_id
}
