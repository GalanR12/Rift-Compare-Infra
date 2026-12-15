ephemeral "random_password" "django_secret_key" {
  length      = 64
  special     = false
  upper       = true
  lower       = true
  numeric     = true
  min_upper   = 1
  min_lower   = 1
  min_numeric = 1
}

module "key_vault" {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-keyvault-vault.git?ref=v0.13.2"

  name             = var.key_vault_name
  location         = var.location
  parent_id        = data.azurerm_resource_group.workloads.id
  tenant_id        = data.azurerm_client_config.current.tenant_id
  sku_name         = "standard"
  enable_telemetry = false
  tags             = local.common_tags

  legacy_access_policies_enabled = false
  public_network_access_enabled  = true
  purge_protection_enabled       = true
  soft_delete_retention_days     = var.key_vault_soft_delete_retention_days
  # GitHub-hosted runners and the Container Apps control plane cannot be
  # safely allowlisted while only public endpoints are available. Keep the
  # vault reachable over HTTPS and enforce access with Azure RBAC.
  network_acls = null

  role_assignments = {
    deployment_secret_officer = {
      role_definition_id_or_name = "Key Vault Secrets Officer"
      principal_id               = data.azurerm_client_config.current.object_id
      principal_type             = "ServicePrincipal"
      description                = "Allow the deployment service principal to seed and manage application secrets."
    }
    backend_secret_reader = {
      role_definition_id_or_name       = "Key Vault Secrets User"
      principal_id                     = module.identity_backend.principal_id
      principal_type                   = "ServicePrincipal"
      skip_service_principal_aad_check = true
      description                      = "Allow backend and migration workload identities to read application secrets."
    }
  }

  secrets = {
    database_url = {
      name         = "database-url"
      content_type = "postgresql-connection-string"
    }
    django_secret_key = {
      name         = "django-secret-key"
      content_type = "django-secret-key"
    }
    application_insights_connection_string = {
      name         = "application-insights-connection-string"
      content_type = "application-insights-connection-string"
    }
  }

  secrets_value_wo = {
    database_url                           = "postgresql://${var.postgresql_admin_login}:${ephemeral.random_password.postgresql_admin.result}@${module.postgresql.fqdn}:5432/${var.postgresql_database_name}?sslmode=require"
    django_secret_key                      = ephemeral.random_password.django_secret_key.result
    application_insights_connection_string = module.application_insights.connection_string
  }

  secrets_value_wo_version = {
    database_url                           = var.database_credentials_version
    django_secret_key                      = var.application_secret_version
    application_insights_connection_string = 1
  }

  depends_on = [
    module.application_insights,
    module.postgresql,
  ]
}
