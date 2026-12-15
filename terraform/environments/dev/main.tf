data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "workloads" {
  name = var.workload_resource_group_name
}

locals {
  common_tags = merge(var.common_tags, {
    environment = var.environment
  })
}
