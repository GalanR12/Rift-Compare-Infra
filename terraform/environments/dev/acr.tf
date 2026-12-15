module "container_registry" {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-containerregistry-registry.git?ref=v0.9.0"

  name                = var.container_registry_name
  location            = var.location
  resource_group_name = data.azurerm_resource_group.workloads.name
  sku                 = "Standard"

  admin_enabled                 = false
  anonymous_pull_enabled        = false
  public_network_access_enabled = true
  network_rule_bypass_option    = "None"
  # Standard SKU requires export policy support; the registry still requires
  # authenticated, RBAC-authorized access.
  export_policy_enabled = true
  # ABAC-enabled registries do not honor legacy AcrPush or AcrPull roles.
  # Without conditions, the repository roles below grant dev registry-wide access.
  role_assignment_mode    = "AbacRepositoryPermissions"
  zone_redundancy_enabled = false
  enable_telemetry        = false

  role_assignments = {
    deployment_push = {
      role_definition_id_or_name = "Container Registry Repository Writer"
      principal_id               = data.azurerm_client_config.current.object_id
      principal_type             = "ServicePrincipal"
      description                = "Allow the deployment service principal to push images."
    }
    frontend_pull = {
      role_definition_id_or_name       = "Container Registry Repository Reader"
      principal_id                     = module.identity_frontend.principal_id
      principal_type                   = "ServicePrincipal"
      skip_service_principal_aad_check = true
      description                      = "Allow the frontend workload identity to pull images."
    }
    backend_pull = {
      role_definition_id_or_name       = "Container Registry Repository Reader"
      principal_id                     = module.identity_backend.principal_id
      principal_type                   = "ServicePrincipal"
      skip_service_principal_aad_check = true
      description                      = "Allow backend and migration workload identities to pull images."
    }
  }

  tags = local.common_tags
}
