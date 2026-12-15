module "identity_frontend" {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-managedidentity-userassignedidentity.git?ref=v0.6.0"

  name                = var.frontend_identity_name
  location            = var.location
  resource_group_name = data.azurerm_resource_group.workloads.name
  enable_telemetry    = false
  tags                = local.common_tags
}

module "identity_backend" {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-managedidentity-userassignedidentity.git?ref=v0.6.0"

  name                = var.backend_identity_name
  location            = var.location
  resource_group_name = data.azurerm_resource_group.workloads.name
  enable_telemetry    = false
  tags                = local.common_tags
}
