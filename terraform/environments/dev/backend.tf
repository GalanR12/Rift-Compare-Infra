terraform {
  backend "azurerm" {
    resource_group_name  = "rg-plc-tfstate"
    storage_account_name = "sa626plcdptfstate2109"
    container_name       = "tfstate"
    key                  = "rift-compare/dev.tfstate"
    use_azuread_auth     = true
  }
}
