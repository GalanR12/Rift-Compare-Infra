data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "workloads" {
  name = var.workload_resource_group_name
}

locals {
  common_tags = merge(var.common_tags, {
    environment = var.environment
  })
}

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
  export_policy_enabled   = true
  role_assignment_mode    = "AbacRepositoryPermissions"
  zone_redundancy_enabled = false
  enable_telemetry        = false

  role_assignments = {
    deployment_push = {
      role_definition_id_or_name = "AcrPush"
      principal_id               = data.azurerm_client_config.current.object_id
      principal_type             = "ServicePrincipal"
      description                = "Allow the deployment service principal to push images."
    }
  }

  tags = local.common_tags
}
