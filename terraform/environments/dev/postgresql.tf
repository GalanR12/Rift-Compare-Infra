ephemeral "random_password" "postgresql_admin" {
  length      = 32
  special     = false
  upper       = true
  lower       = true
  numeric     = true
  min_upper   = 1
  min_lower   = 1
  min_numeric = 1
}

module "postgresql" {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-dbforpostgresql-flexibleserver.git?ref=v0.3.0"

  name                = var.postgresql_server_name
  location            = var.location
  resource_group_name = data.azurerm_resource_group.workloads.name

  sku_name       = var.postgresql_sku_name
  server_version = "16"
  create_mode    = "Default"
  storage_mb     = 32768
  # Keep the provisioned storage capped so the Azure trial credit is not
  # consumed by unexpected automatic growth.
  auto_grow_enabled = false

  administrator_login               = var.postgresql_admin_login
  administrator_password_wo         = ephemeral.random_password.postgresql_admin.result
  administrator_password_wo_version = tostring(var.database_credentials_version)

  authentication = {
    active_directory_auth_enabled = false
    password_auth_enabled         = true
  }

  backup_retention_days        = var.postgresql_backup_retention_days
  geo_redundant_backup_enabled = false
  high_availability            = null

  public_network_access_enabled = false
  delegated_subnet_id           = module.virtual_network.subnets["postgresql"].resource_id
  private_dns_zone_id           = module.postgresql_private_dns.resource_id
  firewall_rules                = {}

  databases = {
    application = {
      name = var.postgresql_database_name
    }
  }

  diagnostic_settings = {
    to_log_analytics = {
      name                  = "diag-${var.postgresql_server_name}"
      workspace_resource_id = module.log_analytics.resource_id
    }
  }

  enable_telemetry = false
  tags             = local.common_tags

  depends_on = [
    module.log_analytics,
    module.postgresql_private_dns,
  ]
}
