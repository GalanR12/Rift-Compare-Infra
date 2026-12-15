module "log_analytics" {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-operationalinsights-workspace.git?ref=v0.8.0"

  name                                      = var.log_analytics_workspace_name
  location                                  = var.location
  parent_id                                 = data.azurerm_resource_group.workloads.id
  log_analytics_workspace_sku               = "PerGB2018"
  log_analytics_workspace_retention_in_days = var.log_analytics_retention_days
  enable_telemetry                          = false
  tags                                      = local.common_tags
}

module "application_insights" {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-insights-component.git?ref=v0.5.0"

  name                       = var.application_insights_name
  location                   = var.location
  parent_id                  = data.azurerm_resource_group.workloads.id
  workspace_id               = module.log_analytics.resource_id
  application_type           = "web"
  retention_in_days          = var.application_insights_retention_days
  daily_data_cap_in_gb       = var.application_insights_daily_data_cap_gb
  sampling_percentage        = 100
  internet_ingestion_enabled = true
  internet_query_enabled     = true
  enable_telemetry           = false
  tags                       = local.common_tags
}
