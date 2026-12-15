# Rift Compare Infrastructure

Terraform and GitHub Actions for the Rift Compare Azure platform. The
configuration uses Azure Verified Modules pinned to exact repository tags.

## Current scope

The baseline provisions:

- the existing Azure Container Registry (`acrplcrcdev`) with admin access and
  anonymous pull disabled;
- a workload virtual network with dedicated, delegated subnets for Azure
  Container Apps and PostgreSQL Flexible Server;
- a private `privatelink.postgres.database.azure.com` DNS zone linked to that
  network;
- PostgreSQL Flexible Server 16 (`B_Standard_B1ms`, 32 GiB storage, 7-day
  backups) with public network access disabled and no firewall rules;
- a private, workspace-based Application Insights component and Log Analytics
  workspace;
- separate user-assigned managed identities for the frontend and backend
  workloads;
- a standard Key Vault using Azure RBAC, soft delete, and purge protection;
- an Azure Container Apps managed environment integrated with the delegated
  subnet and Log Analytics.

The baseline does **not** create the application Container Apps yet. A second
reviewed change enables them after the images, secrets, and application
cloud-readiness work are ready:

```hcl
deploy_application   = true
enable_migration_job = true # optional manual `manage.py migrate` job
container_image_tag  = "<immutable-tag-or-git-sha>"
```

Those toggles live in `terraform/environments/dev/terraform.tfvars`. The
defaults keep the application workloads disabled so a plan does not fail on
image tags or secrets that do not exist yet.

When application deployment is enabled, the configuration creates:

- an external frontend Container App on port 8080;
- an internal backend Container App on port 8000;
- an optional manual Container Apps migration job;
- managed-identity `AcrPull` access to the existing registry;
- Key Vault references for the database URL, Django secret, Application
  Insights connection string, and Riot API key.

## Architecture boundaries

- Subscription: `0c7e6183-4c0d-4f30-929e-536462ac9b14`
- Workload resource group: `rg-workloads`
- Region: `swedencentral`
- Terraform state: `sa626plcdptfstate2109/tfstate`, key
  `rift-compare/dev.tfstate`
- Every new pull request targets `main`.
- Kubernetes, AKS, Argo CD, Helm, GitOps manifests, and GHCR publishing remain
  out of scope for this phase.

Standard GitHub-hosted runners cannot be safely allowlisted on the ACR
firewall, so the registry keeps its public endpoint while admin access,
anonymous pull, and unauthenticated access remain disabled.

Key Vault also keeps a public HTTPS endpoint because the GitHub-hosted runner
must seed write-only secrets and Container Apps resolves Key Vault references
through the platform. Legacy access policies are disabled, Azure RBAC is
required, the deployment service principal has only `Key Vault Secrets
Officer`, the backend identity has only `Key Vault Secrets User`, and purge
protection is enabled.

## TLS and network behavior

- The frontend Container App receives the default Azure Container Apps
  hostname and managed `*.azurecontainerapps.io` TLS certificate when enabled.
  Its ingress rejects plain HTTP and redirects clients to HTTPS.
- The backend Container App has internal ingress only.
- PostgreSQL is reachable only through the delegated VNet subnet and private
  DNS. The generated Key Vault URL includes `sslmode=require`.
- No custom domain or customer-managed certificate is created in this phase.

## Required GitHub configuration

The existing encrypted repository secrets are used by both workflows:

```text
ARM_CLIENT_ID
ARM_CLIENT_SECRET
ARM_TENANT_ID
ARM_SUBSCRIPTION_ID
```

The deployment service principal needs `Storage Blob Data Contributor` on the
state storage account and the permissions already assigned in `rg-workloads`.
It is intentionally not granted subscription-wide permissions. GitHub OIDC
should replace the client-secret bridge in a separate approved change.

## Before the first merge to main

The deployment service principal has `Owner` only at `rg-workloads`, so it
cannot register subscription-scoped Azure resource providers itself. Sign in
as the subscription owner and register these providers once:

```powershell
az provider register --namespace Microsoft.App
az provider register --namespace Microsoft.DBforPostgreSQL
az provider register --namespace Microsoft.KeyVault
az provider register --namespace Microsoft.ManagedIdentity
az provider register --namespace Microsoft.Network
az provider register --namespace Microsoft.OperationalInsights
az provider register --namespace microsoft.insights
```

Microsoft.ContainerRegistry is already registered. Confirm all providers show
`Registered`:

```powershell
az provider show --namespace Microsoft.App --query registrationState -o tsv
```

The pull-request workflow reports provider states in its step summary. The
apply workflow fails before planning if any required provider is still not
registered, preventing a partial deployment.

## Before enabling application workloads

Complete these steps after the baseline has been applied:

1. Build and push the frontend and backend images to
   `acrplcrcdev.azurecr.io` with an immutable tag.
2. Make the backend cloud-ready. The local application currently uses SQLite;
   it must support PostgreSQL through `DATABASE_URL` before the backend
   Container App can be enabled. Confirm that container-to-container routing
   from the frontend proxy to the internal backend matches the deployed
   hostnames/ports.
3. Add the Riot API key to Key Vault without committing it to Git:

   ```powershell
   az keyvault secret set `
     --vault-name kv-plc-rift-dev-2109 `
     --name riot-api-key `
     --value "<riot-api-key>"
   ```

4. In a reviewed pull request, set `deploy_application = true` and an immutable
   `container_image_tag` in `terraform/environments/dev/terraform.tfvars`.
   Enable `enable_migration_job` only if a separate migration execution is
   needed.

The PostgreSQL administrator password, `database-url`,
`django-secret-key`, and `application-insights-connection-string` are generated
with ephemeral values and passed through Terraform write-only arguments. They
are stored in Key Vault and are not written to Terraform state. If a generated
credential must be rotated, increment `database_credentials_version` or
`application_secret_version`.

## Workflows

- `terraform-plan.yml` runs on same-repository pull requests: formatting,
  TFLint, Trivy, Gitleaks, provider status reporting, init, validate, tests,
  and a read-only Terraform plan.
- `terraform-apply.yml` runs only after a reviewed merge to `main`. It verifies
  provider registration, creates a fresh plan, and applies that exact plan.

Never apply a plan created by an unrelated pull request.

## Local checks

From `terraform/environments/dev`:

```powershell
terraform fmt -check -recursive
terraform init
terraform validate
terraform test
tflint --init
tflint
```

From the repository root:

```powershell
trivy config . --severity CRITICAL,HIGH --exit-code 1
gitleaks dir . --no-banner
```

Do not run `terraform apply` locally. The reviewed merge to `main` is the
approval gate for the apply workflow.

## Layout

```text
.github/workflows/
  terraform-plan.yml
  terraform-apply.yml
terraform/environments/dev/
  acr.tf
  container-apps.tf
  identities.tf
  key-vault.tf
  network.tf
  observability.tf
  postgresql.tf
  terraform.tfvars
  tests/configuration.tftest.hcl
```
