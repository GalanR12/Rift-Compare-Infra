<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | = 1.17.3 |
| <a name="requirement_azapi"></a> [azapi](#requirement\_azapi) | ~> 2.12 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | = 4.81.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | = 3.9.1 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 4.81.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_application_insights"></a> [application\_insights](#module\_application\_insights) | git::https://github.com/Azure/terraform-azurerm-avm-res-insights-component.git | v0.5.0 |
| <a name="module_backend_container_app"></a> [backend\_container\_app](#module\_backend\_container\_app) | git::https://github.com/Azure/terraform-azurerm-avm-res-app-containerapp.git | v0.10.0 |
| <a name="module_container_app_environment"></a> [container\_app\_environment](#module\_container\_app\_environment) | git::https://github.com/Azure/terraform-azurerm-avm-res-app-managedenvironment.git | v0.6.0 |
| <a name="module_container_registry"></a> [container\_registry](#module\_container\_registry) | git::https://github.com/Azure/terraform-azurerm-avm-res-containerregistry-registry.git | v0.9.0 |
| <a name="module_frontend_container_app"></a> [frontend\_container\_app](#module\_frontend\_container\_app) | git::https://github.com/Azure/terraform-azurerm-avm-res-app-containerapp.git | v0.10.0 |
| <a name="module_identity_backend"></a> [identity\_backend](#module\_identity\_backend) | git::https://github.com/Azure/terraform-azurerm-avm-res-managedidentity-userassignedidentity.git | v0.6.0 |
| <a name="module_identity_frontend"></a> [identity\_frontend](#module\_identity\_frontend) | git::https://github.com/Azure/terraform-azurerm-avm-res-managedidentity-userassignedidentity.git | v0.6.0 |
| <a name="module_key_vault"></a> [key\_vault](#module\_key\_vault) | git::https://github.com/Azure/terraform-azurerm-avm-res-keyvault-vault.git | v0.13.2 |
| <a name="module_log_analytics"></a> [log\_analytics](#module\_log\_analytics) | git::https://github.com/Azure/terraform-azurerm-avm-res-operationalinsights-workspace.git | v0.8.0 |
| <a name="module_migration_job"></a> [migration\_job](#module\_migration\_job) | git::https://github.com/Azure/terraform-azurerm-avm-res-app-job.git | v0.3.0 |
| <a name="module_postgresql"></a> [postgresql](#module\_postgresql) | git::https://github.com/Azure/terraform-azurerm-avm-res-dbforpostgresql-flexibleserver.git | v0.3.0 |
| <a name="module_postgresql_private_dns"></a> [postgresql\_private\_dns](#module\_postgresql\_private\_dns) | git::https://github.com/Azure/terraform-azurerm-avm-res-network-privatednszone.git | v0.6.0 |
| <a name="module_virtual_network"></a> [virtual\_network](#module\_virtual\_network) | git::https://github.com/Azure/terraform-azurerm-avm-res-network-virtualnetwork.git | v0.23.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/4.81.0/docs/data-sources/client_config) | data source |
| [azurerm_resource_group.workloads](https://registry.terraform.io/providers/hashicorp/azurerm/4.81.0/docs/data-sources/resource_group) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_application_insights_daily_data_cap_gb"></a> [application\_insights\_daily\_data\_cap\_gb](#input\_application\_insights\_daily\_data\_cap\_gb) | Daily Application Insights ingestion cap in GB. | `number` | `1` | no |
| <a name="input_application_insights_name"></a> [application\_insights\_name](#input\_application\_insights\_name) | Name of the Application Insights component. | `string` | `"appi-plc-rift-dev"` | no |
| <a name="input_application_insights_retention_days"></a> [application\_insights\_retention\_days](#input\_application\_insights\_retention\_days) | Application Insights data retention period in days. | `number` | `30` | no |
| <a name="input_application_secret_version"></a> [application\_secret\_version](#input\_application\_secret\_version) | Version tracker for the write-only generated Django secret key. | `number` | `1` | no |
| <a name="input_backend_allowed_hosts"></a> [backend\_allowed\_hosts](#input\_backend\_allowed\_hosts) | Comma-separated DJANGO\_ALLOWED\_HOSTS value passed to the internal backend, including localhost for Container Apps health probes. | `string` | `"127.0.0.1,localhost,.azurecontainerapps.io"` | no |
| <a name="input_backend_container_app_name"></a> [backend\_container\_app\_name](#input\_backend\_container\_app\_name) | Name of the internal backend Container App. | `string` | `"ca-plc-rift-backend-dev"` | no |
| <a name="input_backend_csrf_trusted_origins"></a> [backend\_csrf\_trusted\_origins](#input\_backend\_csrf\_trusted\_origins) | Comma-separated DJANGO\_CSRF\_TRUSTED\_ORIGINS value passed to the internal backend. | `string` | `"https://*.azurecontainerapps.io"` | no |
| <a name="input_backend_identity_name"></a> [backend\_identity\_name](#input\_backend\_identity\_name) | Name of the user-assigned managed identity used by the backend Container App and migration job. | `string` | `"id-plc-rift-backend-dev"` | no |
| <a name="input_backend_image_repository"></a> [backend\_image\_repository](#input\_backend\_image\_repository) | ACR repository name containing the backend image. | `string` | `"backend"` | no |
| <a name="input_common_tags"></a> [common\_tags](#input\_common\_tags) | Tags applied to managed resources. | `map(string)` | <pre>{<br/>  "managed_by": "terraform",<br/>  "owner": "GalanR12",<br/>  "project": "rift-compare"<br/>}</pre> | no |
| <a name="input_container_apps_environment_name"></a> [container\_apps\_environment\_name](#input\_container\_apps\_environment\_name) | Name of the Azure Container Apps managed environment. | `string` | `"cae-plc-rift-dev"` | no |
| <a name="input_container_apps_subnet_name"></a> [container\_apps\_subnet\_name](#input\_container\_apps\_subnet\_name) | Name of the delegated subnet used by Azure Container Apps infrastructure. | `string` | `"snet-plc-aca-dev"` | no |
| <a name="input_container_apps_subnet_prefix"></a> [container\_apps\_subnet\_prefix](#input\_container\_apps\_subnet\_prefix) | CIDR prefix for the Container Apps infrastructure subnet. It must be /23 or larger. | `string` | `"10.42.0.0/23"` | no |
| <a name="input_container_image_tag"></a> [container\_image\_tag](#input\_container\_image\_tag) | Immutable image tag deployed to both Container Apps. Set this when deploy\_application is enabled. | `string` | `"main"` | no |
| <a name="input_container_registry_name"></a> [container\_registry\_name](#input\_container\_registry\_name) | Globally unique Azure Container Registry name. | `string` | `"acrplcrcdev"` | no |
| <a name="input_database_credentials_version"></a> [database\_credentials\_version](#input\_database\_credentials\_version) | Version tracker for the write-only PostgreSQL administrator password and its Key Vault connection string. | `number` | `1` | no |
| <a name="input_deploy_application"></a> [deploy\_application](#input\_deploy\_application) | Create frontend and backend Container Apps. Keep false until images, Riot API secret, and app cloud-readiness prerequisites are complete. | `bool` | `false` | no |
| <a name="input_enable_migration_job"></a> [enable\_migration\_job](#input\_enable\_migration\_job) | Create the optional manual Container Apps database migration job. | `bool` | `false` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Deployment environment name. | `string` | `"dev"` | no |
| <a name="input_frontend_container_app_name"></a> [frontend\_container\_app\_name](#input\_frontend\_container\_app\_name) | Name of the external frontend Container App. | `string` | `"ca-plc-rift-frontend-dev"` | no |
| <a name="input_frontend_identity_name"></a> [frontend\_identity\_name](#input\_frontend\_identity\_name) | Name of the user-assigned managed identity used by the frontend Container App. | `string` | `"id-plc-rift-frontend-dev"` | no |
| <a name="input_frontend_image_repository"></a> [frontend\_image\_repository](#input\_frontend\_image\_repository) | ACR repository name containing the frontend image. | `string` | `"frontend"` | no |
| <a name="input_key_vault_name"></a> [key\_vault\_name](#input\_key\_vault\_name) | Globally unique Key Vault name used for application secrets. | `string` | `"kv-plc-rift-dev-2109"` | no |
| <a name="input_key_vault_soft_delete_retention_days"></a> [key\_vault\_soft\_delete\_retention\_days](#input\_key\_vault\_soft\_delete\_retention\_days) | Key Vault soft-delete retention in days. | `number` | `7` | no |
| <a name="input_location"></a> [location](#input\_location) | Azure region for workload resources. | `string` | `"swedencentral"` | no |
| <a name="input_log_analytics_retention_days"></a> [log\_analytics\_retention\_days](#input\_log\_analytics\_retention\_days) | Log Analytics retention period in days. | `number` | `30` | no |
| <a name="input_log_analytics_workspace_name"></a> [log\_analytics\_workspace\_name](#input\_log\_analytics\_workspace\_name) | Name of the Log Analytics workspace used for platform and application telemetry. | `string` | `"log-plc-rift-dev"` | no |
| <a name="input_migration_job_name"></a> [migration\_job\_name](#input\_migration\_job\_name) | Name of the optional manual Container Apps migration job. | `string` | `"job-plc-rift-migrate-dev"` | no |
| <a name="input_postgresql_admin_login"></a> [postgresql\_admin\_login](#input\_postgresql\_admin\_login) | Administrator login for the PostgreSQL Flexible Server. | `string` | `"riftadmin"` | no |
| <a name="input_postgresql_backup_retention_days"></a> [postgresql\_backup\_retention\_days](#input\_postgresql\_backup\_retention\_days) | PostgreSQL automated backup retention in days. | `number` | `7` | no |
| <a name="input_postgresql_database_name"></a> [postgresql\_database\_name](#input\_postgresql\_database\_name) | Application database created on the PostgreSQL Flexible Server. | `string` | `"rift_compare"` | no |
| <a name="input_postgresql_server_name"></a> [postgresql\_server\_name](#input\_postgresql\_server\_name) | Globally unique PostgreSQL Flexible Server name. | `string` | `"psql-plc-rift-dev-2109"` | no |
| <a name="input_postgresql_sku_name"></a> [postgresql\_sku\_name](#input\_postgresql\_sku\_name) | Small General Purpose PostgreSQL SKU used to stay within the Azure trial credit while retaining support in swedencentral. | `string` | `"GP_Standard_D2ds_v5"` | no |
| <a name="input_postgresql_subnet_name"></a> [postgresql\_subnet\_name](#input\_postgresql\_subnet\_name) | Name of the delegated subnet used by PostgreSQL Flexible Server. | `string` | `"snet-plc-pg-dev"` | no |
| <a name="input_postgresql_subnet_prefix"></a> [postgresql\_subnet\_prefix](#input\_postgresql\_subnet\_prefix) | CIDR prefix for the PostgreSQL Flexible Server subnet. | `string` | `"10.42.2.0/24"` | no |
| <a name="input_virtual_network_address_space"></a> [virtual\_network\_address\_space](#input\_virtual\_network\_address\_space) | Address space assigned to the workload virtual network. | `string` | `"10.42.0.0/16"` | no |
| <a name="input_virtual_network_name"></a> [virtual\_network\_name](#input\_virtual\_network\_name) | Name of the workload virtual network. | `string` | `"vnet-plc-rift-dev"` | no |
| <a name="input_workload_resource_group_name"></a> [workload\_resource\_group\_name](#input\_workload\_resource\_group\_name) | Resource group that contains workload resources. | `string` | `"rg-workloads"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_application_deployment_enabled"></a> [application\_deployment\_enabled](#output\_application\_deployment\_enabled) | Whether frontend and backend Container App resources are managed by this configuration. |
| <a name="output_application_insights_resource_id"></a> [application\_insights\_resource\_id](#output\_application\_insights\_resource\_id) | Azure resource ID of the Application Insights component. |
| <a name="output_backend_container_app_internal_fqdn"></a> [backend\_container\_app\_internal\_fqdn](#output\_backend\_container\_app\_internal\_fqdn) | Internal FQDN of the backend Container App when application deployment is enabled. |
| <a name="output_backend_identity_client_id"></a> [backend\_identity\_client\_id](#output\_backend\_identity\_client\_id) | Client ID of the backend user-assigned managed identity. |
| <a name="output_container_apps_environment_default_domain"></a> [container\_apps\_environment\_default\_domain](#output\_container\_apps\_environment\_default\_domain) | Default Azure Container Apps domain for the managed environment. |
| <a name="output_container_apps_environment_name"></a> [container\_apps\_environment\_name](#output\_container\_apps\_environment\_name) | Name of the Azure Container Apps managed environment. |
| <a name="output_container_apps_environment_resource_id"></a> [container\_apps\_environment\_resource\_id](#output\_container\_apps\_environment\_resource\_id) | Azure resource ID of the Azure Container Apps managed environment. |
| <a name="output_container_registry_login_server"></a> [container\_registry\_login\_server](#output\_container\_registry\_login\_server) | Login server used by container clients. |
| <a name="output_container_registry_name"></a> [container\_registry\_name](#output\_container\_registry\_name) | Name of the development container registry. |
| <a name="output_container_registry_resource_id"></a> [container\_registry\_resource\_id](#output\_container\_registry\_resource\_id) | Azure resource ID of the development container registry. |
| <a name="output_frontend_container_app_url"></a> [frontend\_container\_app\_url](#output\_frontend\_container\_app\_url) | Public HTTPS URL of the frontend Container App when application deployment is enabled. |
| <a name="output_frontend_identity_client_id"></a> [frontend\_identity\_client\_id](#output\_frontend\_identity\_client\_id) | Client ID of the frontend user-assigned managed identity. |
| <a name="output_key_vault_name"></a> [key\_vault\_name](#output\_key\_vault\_name) | Name of the application Key Vault. |
| <a name="output_key_vault_uri"></a> [key\_vault\_uri](#output\_key\_vault\_uri) | URI of the application Key Vault. |
| <a name="output_log_analytics_workspace_resource_id"></a> [log\_analytics\_workspace\_resource\_id](#output\_log\_analytics\_workspace\_resource\_id) | Azure resource ID of the Log Analytics workspace. |
| <a name="output_postgresql_database_name"></a> [postgresql\_database\_name](#output\_postgresql\_database\_name) | Application database created on PostgreSQL. |
| <a name="output_postgresql_server_fqdn"></a> [postgresql\_server\_fqdn](#output\_postgresql\_server\_fqdn) | Private FQDN of the PostgreSQL Flexible Server. |
| <a name="output_virtual_network_resource_id"></a> [virtual\_network\_resource\_id](#output\_virtual\_network\_resource\_id) | Azure resource ID of the workload virtual network. |
<!-- END_TF_DOCS -->
