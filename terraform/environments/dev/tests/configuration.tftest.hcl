mock_provider "azapi" {}

mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      object_id       = "00000000-0000-0000-0000-000000000001"
      subscription_id = "00000000-0000-0000-0000-000000000002"
      tenant_id       = "00000000-0000-0000-0000-000000000003"
    }
  }

  mock_data "azurerm_resource_group" {
    defaults = {
      id       = "/subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-workloads"
      location = "swedencentral"
      name     = "rg-workloads"
    }
  }
}

run "baseline_defers_application_workloads" {
  command = plan

  variables {
    deploy_application   = false
    enable_migration_job = false
  }

  assert {
    condition     = output.application_deployment_enabled == false
    error_message = "Application deployment must be disabled by default until prerequisites are complete."
  }

  assert {
    condition     = output.frontend_container_app_url == null
    error_message = "Frontend Container App URL must be absent while deployment is disabled."
  }
}

run "uses_cost_controlled_postgresql_sku_by_default" {
  command = plan

  assert {
    condition     = var.postgresql_sku_name == "GP_Standard_D2ds_v5"
    error_message = "The default PostgreSQL SKU must remain the small General Purpose v5 SKU approved for the Azure trial credit."
  }
}

run "backend_health_probe_hosts_are_allowed_by_default" {
  command = plan

  assert {
    condition     = contains(split(",", var.backend_allowed_hosts), "127.0.0.1") && contains(split(",", var.backend_allowed_hosts), "localhost")
    error_message = "Default backend allowed hosts must include localhost and 127.0.0.1 for Container Apps health probes."
  }
}

run "reject_larger_postgresql_sku" {
  command = plan

  variables {
    postgresql_sku_name = "GP_Standard_D4ds_v5"
  }

  expect_failures = [
    var.postgresql_sku_name,
  ]
}

run "application_workloads_can_be_enabled" {
  command = plan

  variables {
    container_image_tag  = "test-sha"
    deploy_application   = true
    enable_migration_job = true
  }

  assert {
    condition     = output.application_deployment_enabled == true
    error_message = "Application deployment output must reflect the enabled toggle."
  }
}

run "reject_invalid_registry_name" {
  command = plan

  variables {
    container_registry_name = "invalid-name"
  }

  expect_failures = [
    var.container_registry_name,
  ]
}

run "reject_invalid_container_apps_subnet" {
  command = plan

  variables {
    container_apps_subnet_prefix = "not-a-cidr"
  }

  expect_failures = [
    var.container_apps_subnet_prefix,
  ]
}

run "reject_invalid_image_tag" {
  command = plan

  variables {
    container_image_tag = "bad tag!"
  }

  expect_failures = [
    var.container_image_tag,
  ]
}
