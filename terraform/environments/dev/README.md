<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | = 1.17.3 |
| <a name="requirement_azapi"></a> [azapi](#requirement\_azapi) | ~> 2.12 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | = 4.81.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 4.81.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_container_registry"></a> [container\_registry](#module\_container\_registry) | git::https://github.com/Azure/terraform-azurerm-avm-res-containerregistry-registry.git | v0.9.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/4.81.0/docs/data-sources/client_config) | data source |
| [azurerm_resource_group.workloads](https://registry.terraform.io/providers/hashicorp/azurerm/4.81.0/docs/data-sources/resource_group) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_common_tags"></a> [common\_tags](#input\_common\_tags) | Tags applied to managed resources. | `map(string)` | <pre>{<br/>  "managed_by": "terraform",<br/>  "owner": "GalanR12",<br/>  "project": "rift-compare"<br/>}</pre> | no |
| <a name="input_container_registry_name"></a> [container\_registry\_name](#input\_container\_registry\_name) | Globally unique Azure Container Registry name. | `string` | `"acrplcrcdev"` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Deployment environment name. | `string` | `"dev"` | no |
| <a name="input_location"></a> [location](#input\_location) | Azure region for workload resources. | `string` | `"swedencentral"` | no |
| <a name="input_workload_resource_group_name"></a> [workload\_resource\_group\_name](#input\_workload\_resource\_group\_name) | Resource group that contains workload resources. | `string` | `"rg-workloads"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_container_registry_login_server"></a> [container\_registry\_login\_server](#output\_container\_registry\_login\_server) | Login server used by container clients. |
| <a name="output_container_registry_name"></a> [container\_registry\_name](#output\_container\_registry\_name) | Name of the development container registry. |
| <a name="output_container_registry_resource_id"></a> [container\_registry\_resource\_id](#output\_container\_registry\_resource\_id) | Azure resource ID of the development container registry. |
<!-- END_TF_DOCS -->