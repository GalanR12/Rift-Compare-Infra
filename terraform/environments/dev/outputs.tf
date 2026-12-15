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

output "virtual_network_resource_id" {
  description = "Azure resource ID of the workload virtual network."
  value       = module.virtual_network.resource_id
}

output "log_analytics_workspace_resource_id" {
  description = "Azure resource ID of the Log Analytics workspace."
  value       = module.log_analytics.resource_id
}

output "application_insights_resource_id" {
  description = "Azure resource ID of the Application Insights component."
  value       = module.application_insights.resource_id
}

output "postgresql_server_fqdn" {
  description = "Private FQDN of the PostgreSQL Flexible Server."
  value       = module.postgresql.fqdn
}

output "postgresql_database_name" {
  description = "Application database created on PostgreSQL."
  value       = var.postgresql_database_name
}

output "key_vault_name" {
  description = "Name of the application Key Vault."
  value       = module.key_vault.name
}

output "key_vault_uri" {
  description = "URI of the application Key Vault."
  value       = module.key_vault.uri
}

output "frontend_identity_client_id" {
  description = "Client ID of the frontend user-assigned managed identity."
  value       = module.identity_frontend.client_id
}

output "backend_identity_client_id" {
  description = "Client ID of the backend user-assigned managed identity."
  value       = module.identity_backend.client_id
}

output "container_apps_environment_name" {
  description = "Name of the Azure Container Apps managed environment."
  value       = module.container_app_environment.name
}

output "container_apps_environment_default_domain" {
  description = "Default Azure Container Apps domain for the managed environment."
  value       = module.container_app_environment.default_domain
}

output "container_apps_environment_resource_id" {
  description = "Azure resource ID of the Azure Container Apps managed environment."
  value       = module.container_app_environment.resource_id
}

output "frontend_container_app_url" {
  description = "Public HTTPS URL of the frontend Container App when application deployment is enabled."
  value       = try(module.frontend_container_app[0].fqdn_url, null)
}

output "backend_container_app_internal_fqdn" {
  description = "Internal FQDN of the backend Container App when application deployment is enabled."
  value       = try(module.backend_container_app[0].latest_revision_fqdn, null)
}

output "application_deployment_enabled" {
  description = "Whether frontend and backend Container App resources are managed by this configuration."
  value       = var.deploy_application
}
