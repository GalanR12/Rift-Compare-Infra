provider "azapi" {}

provider "azurerm" {
  features {}

  # Registration is a subscription-scoped operation. The deployment identity is
  # intentionally scoped to rg-workloads and must not mutate subscription state.
  resource_provider_registrations = "none"
}
