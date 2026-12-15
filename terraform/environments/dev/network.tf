module "virtual_network" {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-network-virtualnetwork.git?ref=v0.23.0"

  name          = var.virtual_network_name
  location      = var.location
  parent_id     = data.azurerm_resource_group.workloads.id
  address_space = [var.virtual_network_address_space]

  subnets = {
    container_apps = {
      name                            = var.container_apps_subnet_name
      address_prefixes                = [var.container_apps_subnet_prefix]
      default_outbound_access_enabled = true
      delegations = [
        {
          name = "container-apps"
          service_delegation = {
            name = "Microsoft.App/environments"
          }
        }
      ]
    }
    postgresql = {
      name              = var.postgresql_subnet_name
      address_prefixes  = [var.postgresql_subnet_prefix]
      service_endpoints = ["Microsoft.Storage"]
      delegations = [
        {
          name = "postgresql-flexible-server"
          service_delegation = {
            name = "Microsoft.DBforPostgreSQL/flexibleServers"
          }
        }
      ]
    }
  }

  enable_telemetry = false
  tags             = local.common_tags
}

module "postgresql_private_dns" {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-network-privatednszone.git?ref=v0.6.0"

  domain_name = "privatelink.postgres.database.azure.com"
  parent_id   = data.azurerm_resource_group.workloads.id

  virtual_network_links = {
    workload = {
      name               = "link-${var.virtual_network_name}"
      virtual_network_id = module.virtual_network.resource_id
    }
  }

  enable_telemetry = false
  tags             = local.common_tags
}
