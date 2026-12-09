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
}

variable "workload_resource_group_name" {
  description = "Resource group that contains workload resources."
  type        = string
  default     = "rg-workloads"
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

variable "common_tags" {
  description = "Tags applied to managed resources."
  type        = map(string)
  default = {
    managed_by = "terraform"
    owner      = "GalanR12"
    project    = "rift-compare"
  }
}
