mock_provider "azapi" {}
mock_provider "azurerm" {}

run "reject_invalid_registry_name" {
  command = plan

  variables {
    container_registry_name = "invalid-name"
  }

  expect_failures = [
    var.container_registry_name,
  ]
}
