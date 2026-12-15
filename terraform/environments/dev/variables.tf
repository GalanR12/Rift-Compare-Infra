variable "environment" {
  description = "Deployment environment name."
  type        = string
  default     = "dev"

  validation {
    condition     = var.environment == "dev"
    error_message = "This root module currently supports only the dev environment."
  }
}

variable "location" {
  description = "Azure region for workload resources."
  type        = string
  default     = "swedencentral"

  validation {
    condition     = var.location == "swedencentral"
    error_message = "The current workload resource group and approved topology are pinned to swedencentral."
  }
}

variable "workload_resource_group_name" {
  description = "Resource group that contains workload resources."
  type        = string
  default     = "rg-workloads"

  validation {
    condition     = var.workload_resource_group_name == "rg-workloads"
    error_message = "This root module manages only the existing rg-workloads resource group."
  }
}

variable "container_registry_name" {
  description = "Globally unique Azure Container Registry name."
  type        = string
  default     = "acrplcrcdev"

  validation {
    condition     = can(regex("^[A-Za-z0-9]{5,50}$", var.container_registry_name))
    error_message = "ACR name must contain 5-50 letters and digits."
  }
}

variable "virtual_network_name" {
  description = "Name of the workload virtual network."
  type        = string
  default     = "vnet-plc-rift-dev"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9._-]{1,62}[A-Za-z0-9_]$", var.virtual_network_name))
    error_message = "Virtual network name must be 3-64 characters using letters, digits, dots, underscores, or hyphens."
  }
}

variable "virtual_network_address_space" {
  description = "Address space assigned to the workload virtual network."
  type        = string
  default     = "10.42.0.0/16"

  validation {
    condition     = can(cidrhost(var.virtual_network_address_space, 0))
    error_message = "Virtual network address space must be a valid IPv4 CIDR."
  }
}

variable "container_apps_subnet_name" {
  description = "Name of the delegated subnet used by Azure Container Apps infrastructure."
  type        = string
  default     = "snet-plc-aca-dev"
}

variable "container_apps_subnet_prefix" {
  description = "CIDR prefix for the Container Apps infrastructure subnet. It must be /23 or larger."
  type        = string
  default     = "10.42.0.0/23"

  validation {
    condition     = can(cidrhost(var.container_apps_subnet_prefix, 0))
    error_message = "Container Apps subnet prefix must be a valid IPv4 CIDR."
  }
}

variable "postgresql_subnet_name" {
  description = "Name of the delegated subnet used by PostgreSQL Flexible Server."
  type        = string
  default     = "snet-plc-pg-dev"
}

variable "postgresql_subnet_prefix" {
  description = "CIDR prefix for the PostgreSQL Flexible Server subnet."
  type        = string
  default     = "10.42.2.0/24"

  validation {
    condition     = can(cidrhost(var.postgresql_subnet_prefix, 0))
    error_message = "PostgreSQL subnet prefix must be a valid IPv4 CIDR."
  }
}

variable "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace used for platform and application telemetry."
  type        = string
  default     = "log-plc-rift-dev"
}

variable "log_analytics_retention_days" {
  description = "Log Analytics retention period in days."
  type        = number
  default     = 30

  validation {
    condition     = var.log_analytics_retention_days >= 30 && var.log_analytics_retention_days <= 730
    error_message = "Log Analytics retention must be between 30 and 730 days."
  }
}

variable "application_insights_name" {
  description = "Name of the Application Insights component."
  type        = string
  default     = "appi-plc-rift-dev"
}

variable "application_insights_retention_days" {
  description = "Application Insights data retention period in days."
  type        = number
  default     = 30
}

variable "application_insights_daily_data_cap_gb" {
  description = "Daily Application Insights ingestion cap in GB."
  type        = number
  default     = 1

  validation {
    condition     = var.application_insights_daily_data_cap_gb >= 0
    error_message = "Application Insights daily data cap must be zero or greater."
  }
}

variable "frontend_identity_name" {
  description = "Name of the user-assigned managed identity used by the frontend Container App."
  type        = string
  default     = "id-plc-rift-frontend-dev"
}

variable "backend_identity_name" {
  description = "Name of the user-assigned managed identity used by the backend Container App and migration job."
  type        = string
  default     = "id-plc-rift-backend-dev"
}

variable "key_vault_name" {
  description = "Globally unique Key Vault name used for application secrets."
  type        = string
  default     = "kv-plc-rift-dev-2109"

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9-]{2,22}[A-Za-z0-9]$", var.key_vault_name))
    error_message = "Key Vault name must be 4-24 characters, begin with a letter, and contain only letters, digits, or hyphens."
  }
}

variable "key_vault_soft_delete_retention_days" {
  description = "Key Vault soft-delete retention in days."
  type        = number
  default     = 7

  validation {
    condition     = var.key_vault_soft_delete_retention_days >= 7 && var.key_vault_soft_delete_retention_days <= 90
    error_message = "Key Vault soft-delete retention must be between 7 and 90 days."
  }
}

variable "postgresql_server_name" {
  description = "Globally unique PostgreSQL Flexible Server name."
  type        = string
  default     = "psql-plc-rift-dev-2109"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,61}[a-z0-9]$", var.postgresql_server_name))
    error_message = "PostgreSQL server name must be 4-63 lowercase letters, digits, or hyphens, and cannot start or end with a hyphen."
  }
}

variable "postgresql_sku_name" {
  description = "Small General Purpose PostgreSQL SKU used to stay within the Azure trial credit while retaining support in swedencentral."
  type        = string
  default     = "GP_Standard_D2ds_v5"

  validation {
    condition     = contains(["GP_Standard_D2ds_v5", "GP_Standard_D2ads_v5"], var.postgresql_sku_name)
    error_message = "Use one of the approved small General Purpose v5 PostgreSQL SKUs: GP_Standard_D2ds_v5 or GP_Standard_D2ads_v5."
  }
}

variable "postgresql_database_name" {
  description = "Application database created on the PostgreSQL Flexible Server."
  type        = string
  default     = "rift_compare"

  validation {
    condition     = can(regex("^[a-z_][a-z0-9_]{0,62}$", var.postgresql_database_name))
    error_message = "PostgreSQL database name must be a lowercase SQL identifier."
  }
}

variable "postgresql_admin_login" {
  description = "Administrator login for the PostgreSQL Flexible Server."
  type        = string
  default     = "riftadmin"

  validation {
    condition     = can(regex("^[a-z][a-z0-9_]{2,62}$", var.postgresql_admin_login))
    error_message = "PostgreSQL administrator login must begin with a lowercase letter and contain lowercase letters, digits, or underscores."
  }
}

variable "postgresql_backup_retention_days" {
  description = "PostgreSQL automated backup retention in days."
  type        = number
  default     = 7

  validation {
    condition     = var.postgresql_backup_retention_days >= 7 && var.postgresql_backup_retention_days <= 35
    error_message = "PostgreSQL backup retention must be between 7 and 35 days."
  }
}

variable "container_apps_environment_name" {
  description = "Name of the Azure Container Apps managed environment."
  type        = string
  default     = "cae-plc-rift-dev"
}

variable "frontend_container_app_name" {
  description = "Name of the external frontend Container App."
  type        = string
  default     = "ca-plc-rift-frontend-dev"
}

variable "backend_container_app_name" {
  description = "Name of the internal backend Container App."
  type        = string
  default     = "ca-plc-rift-backend-dev"
}

variable "migration_job_name" {
  description = "Name of the optional manual Container Apps migration job."
  type        = string
  default     = "job-plc-rift-migrate-dev"
}

variable "frontend_image_repository" {
  description = "ACR repository name containing the frontend image."
  type        = string
  default     = "frontend"
}

variable "backend_image_repository" {
  description = "ACR repository name containing the backend image."
  type        = string
  default     = "backend"
}

variable "container_image_tag" {
  description = "Immutable image tag deployed to both Container Apps. Set this when deploy_application is enabled."
  type        = string
  default     = "main"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$", var.container_image_tag))
    error_message = "Container image tag must be 1-128 valid OCI tag characters."
  }
}

variable "deploy_application" {
  description = "Create frontend and backend Container Apps. Keep false until images, Riot API secret, and app cloud-readiness prerequisites are complete."
  type        = bool
  default     = false
}

variable "enable_migration_job" {
  description = "Create the optional manual Container Apps database migration job."
  type        = bool
  default     = false
}

variable "database_credentials_version" {
  description = "Version tracker for the write-only PostgreSQL administrator password and its Key Vault connection string."
  type        = number
  default     = 1

  validation {
    condition     = var.database_credentials_version >= 1
    error_message = "Database credential version must be at least 1."
  }
}

variable "application_secret_version" {
  description = "Version tracker for the write-only generated Django secret key."
  type        = number
  default     = 1

  validation {
    condition     = var.application_secret_version >= 1
    error_message = "Application secret version must be at least 1."
  }
}

variable "backend_allowed_hosts" {
  description = "Comma-separated DJANGO_ALLOWED_HOSTS value passed to the internal backend, including localhost for Container Apps health probes."
  type        = string
  default     = "127.0.0.1,localhost,.azurecontainerapps.io"
}

variable "backend_csrf_trusted_origins" {
  description = "Comma-separated DJANGO_CSRF_TRUSTED_ORIGINS value passed to the internal backend."
  type        = string
  default     = "https://*.azurecontainerapps.io"
}

variable "common_tags" {
  description = "Tags applied to managed resources."
  type        = map(string)
  default = {
    managed_by = "terraform"
    owner      = "GalanR12"
    project    = "rift-compare"
  }
}
