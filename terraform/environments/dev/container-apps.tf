module "container_app_environment" {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-app-managedenvironment.git?ref=v0.6.0"

  name                = var.container_apps_environment_name
  location            = var.location
  resource_group_name = data.azurerm_resource_group.workloads.name
  parent_id           = data.azurerm_resource_group.workloads.id

  vnet_configuration = {
    infrastructure_subnet_id = module.virtual_network.subnets["container_apps"].resource_id
    internal                 = false
  }

  log_analytics_workspace = {
    resource_id = module.log_analytics.resource_id
  }

  managed_certificates = {
    wandata_pl = {
      name                      = "wandata-pl"
      location                  = var.location
      subject_name              = "wandata.pl"
      domain_control_validation = "HTTP"
    }
    www_wandata_pl = {
      name                      = "www-wandata-pl"
      location                  = var.location
      subject_name              = "www.wandata.pl"
      domain_control_validation = "CNAME"
    }
  }

  zone_redundant   = false
  enable_telemetry = false
  tags             = local.common_tags

  depends_on = [
    module.log_analytics,
    module.virtual_network,
  ]
}

module "frontend_container_app" {
  count = var.deploy_application ? 1 : 0

  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-app-containerapp.git?ref=v0.10.0"

  name                                  = var.frontend_container_app_name
  location                              = var.location
  resource_group_name                   = data.azurerm_resource_group.workloads.name
  resource_group_id                     = data.azurerm_resource_group.workloads.id
  container_app_environment_resource_id = module.container_app_environment.resource_id
  revision_mode                         = "Single"

  managed_identities = {
    user_assigned_resource_ids = [module.identity_frontend.resource_id]
  }

  registries = [
    {
      server   = module.container_registry.login_server
      identity = module.identity_frontend.resource_id
    }
  ]

  ingress = {
    external_enabled           = true
    target_port                = 8080
    transport                  = "http"
    allow_insecure_connections = false
    custom_domains = [
      {
        name                     = "wandata.pl"
        certificate_binding_type = "SniEnabled"
        certificate_id           = module.container_app_environment.managed_certificate_resource_ids["wandata_pl"].id
      },
      {
        name                     = "www.wandata.pl"
        certificate_binding_type = "SniEnabled"
        certificate_id           = module.container_app_environment.managed_certificate_resource_ids["www_wandata_pl"].id
      },
    ]
    traffic_weight = [
      {
        latest_revision = true
        percentage      = 100
      }
    ]
  }

  template = {
    min_replicas = 0
    max_replicas = 2
    containers = [
      {
        name   = "frontend"
        image  = "${module.container_registry.login_server}/${var.frontend_image_repository}:${var.container_image_tag}"
        cpu    = 0.25
        memory = "0.5Gi"
        env = [
          {
            name  = "BACKEND_UPSTREAM"
            value = replace(module.backend_container_app[0].fqdn_url, "https://", "http://")
          },
        ]
        readiness_probes = [
          {
            port                    = 8080
            transport               = "HTTP"
            path                    = "/"
            interval_seconds        = 10
            timeout                 = 3
            failure_count_threshold = 3
            success_count_threshold = 1
          }
        ]
        liveness_probes = [
          {
            port                    = 8080
            transport               = "HTTP"
            path                    = "/"
            interval_seconds        = 30
            timeout                 = 3
            failure_count_threshold = 3
          }
        ]
      }
    ]
  }

  enable_telemetry = false
  tags             = local.common_tags

  depends_on = [
    module.container_app_environment,
    module.container_registry,
    module.identity_frontend,
  ]
}

module "backend_container_app" {
  count = var.deploy_application ? 1 : 0

  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-app-containerapp.git?ref=v0.10.0"

  name                                  = var.backend_container_app_name
  location                              = var.location
  resource_group_name                   = data.azurerm_resource_group.workloads.name
  resource_group_id                     = data.azurerm_resource_group.workloads.id
  container_app_environment_resource_id = module.container_app_environment.resource_id
  revision_mode                         = "Single"

  managed_identities = {
    user_assigned_resource_ids = [module.identity_backend.resource_id]
  }

  registries = [
    {
      server   = module.container_registry.login_server
      identity = module.identity_backend.resource_id
    }
  ]

  ingress = {
    # Backend ingress is internal-only. Use HTTP inside the Container Apps
    # environment boundary because the image's public CA bundle cannot verify
    # the environment's internal workload certificate.
    external_enabled           = false
    target_port                = 8000
    transport                  = "http"
    allow_insecure_connections = true
    traffic_weight = [
      {
        latest_revision = true
        percentage      = 100
      }
    ]
  }

  secrets = {
    database_url = {
      name                = "database-url"
      identity            = module.identity_backend.resource_id
      key_vault_secret_id = "${module.key_vault.uri}secrets/database-url"
    }
    django_secret_key = {
      name                = "django-secret-key"
      identity            = module.identity_backend.resource_id
      key_vault_secret_id = "${module.key_vault.uri}secrets/django-secret-key"
    }
    # Seeded manually in Key Vault; intentionally not managed by Terraform.
    riot_api_key = {
      name                = "riot-api-key"
      identity            = module.identity_backend.resource_id
      key_vault_secret_id = "${module.key_vault.uri}secrets/riot-api-key"
    }
    application_insights_connection_string = {
      name                = "application-insights-connection-string"
      identity            = module.identity_backend.resource_id
      key_vault_secret_id = "${module.key_vault.uri}secrets/application-insights-connection-string"
    }
  }

  template = {
    min_replicas = 0
    max_replicas = 3
    containers = [
      {
        name   = "backend"
        image  = "${module.container_registry.login_server}/${var.backend_image_repository}:${var.container_image_tag}"
        cpu    = 0.5
        memory = "1Gi"
        env = [
          {
            name  = "DEPLOY_ENVIRONMENT"
            value = var.environment
          },
          {
            name  = "DJANGO_DEBUG"
            value = "false"
          },
          {
            name        = "DJANGO_SECRET_KEY"
            secret_name = "django-secret-key"
          },
          {
            name        = "DATABASE_URL"
            secret_name = "database-url"
          },
          {
            name        = "RIOT_API_KEY"
            secret_name = "riot-api-key"
          },
          {
            name        = "APPLICATIONINSIGHTS_CONNECTION_STRING"
            secret_name = "application-insights-connection-string"
          },
          {
            name  = "DJANGO_ALLOWED_HOSTS"
            value = var.backend_allowed_hosts
          },
          {
            name  = "DJANGO_CSRF_TRUSTED_ORIGINS"
            value = var.backend_csrf_trusted_origins
          },
        ]
        readiness_probes = [
          {
            port                    = 8000
            transport               = "HTTP"
            path                    = "/api/health/"
            interval_seconds        = 10
            timeout                 = 3
            failure_count_threshold = 3
            success_count_threshold = 1
          }
        ]
        liveness_probes = [
          {
            port                    = 8000
            transport               = "HTTP"
            path                    = "/api/health/"
            interval_seconds        = 30
            timeout                 = 3
            failure_count_threshold = 3
          }
        ]
      }
    ]
  }

  enable_telemetry = false
  tags             = local.common_tags

  depends_on = [
    module.container_app_environment,
    module.container_registry,
    module.identity_backend,
    module.key_vault,
  ]
}

module "migration_job" {
  count = var.enable_migration_job ? 1 : 0

  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-app-job.git?ref=v0.3.0"

  name                                  = var.migration_job_name
  location                              = var.location
  resource_group_name                   = data.azurerm_resource_group.workloads.name
  container_app_environment_resource_id = module.container_app_environment.resource_id
  workload_profile_name                 = "Consumption"

  managed_identities = {
    user_assigned_resource_ids = [module.identity_backend.resource_id]
  }

  registries = [
    {
      server   = module.container_registry.login_server
      identity = module.identity_backend.resource_id
    }
  ]

  secrets = [
    {
      name                = "database-url"
      identity            = module.identity_backend.resource_id
      key_vault_secret_id = "${module.key_vault.uri}secrets/database-url"
    },
    {
      name                = "django-secret-key"
      identity            = module.identity_backend.resource_id
      key_vault_secret_id = "${module.key_vault.uri}secrets/django-secret-key"
    },
  ]

  template = {
    max_replicas = 1
    min_replicas = 1
    container = {
      name    = "migrate"
      image   = "${module.container_registry.login_server}/${var.backend_image_repository}:${var.container_image_tag}"
      cpu     = 0.5
      memory  = "1Gi"
      command = ["python", "manage.py", "migrate", "--noinput"]
      env = [
        {
          name        = "DATABASE_URL"
          secret_name = "database-url"
        },
        {
          name        = "DJANGO_SECRET_KEY"
          secret_name = "django-secret-key"
        },
        {
          name  = "DJANGO_DEBUG"
          value = "false"
        },
      ]
    }
  }

  trigger_config = {
    manual_trigger_config = {
      parallelism              = 1
      replica_completion_count = 1
    }
  }

  replica_retry_limit        = 1
  replica_timeout_in_seconds = 600
  enable_telemetry           = false
  tags                       = local.common_tags

  depends_on = [
    module.container_app_environment,
    module.container_registry,
    module.identity_backend,
    module.key_vault,
  ]
}
