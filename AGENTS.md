# Rift Compare Infrastructure Agent Instructions

## Delivery

- Work only in this repository.
- Create a `feature/<name>` branch from the latest `origin/main`.
- The only delivery path is a pull request targeting `main`.
- Never push `main`, merge, approve your own work, dismiss reviews, enable
  auto-merge, or bypass repository rules.
- The repository owner is the sole merge decision-maker.

## Terraform

- State backend: `rg-plc-tfstate`, storage account
  `sa626plcdptfstate2109`, container `tfstate`.
- Development state key: `rift-compare/dev.tfstate`.
- Use Azure Verified Modules first and pin module versions.
- Keep local operations to format, init, validate, test, provider inspection,
  and plan.
- Never run `terraform apply`, `destroy`, `import`, or state mutation locally.
- Apply automatically only through the GitHub Actions workflow triggered by a
  reviewed merge to `main`.

## Current architecture

- Workload resource group: `rg-workloads`.
- Region: `swedencentral`.
- Initial resource: ACR `acrplcrcdev`.
- ACR admin access and anonymous pull are disabled.
- The public ACR endpoint is intentional while only standard GitHub-hosted
  runners are available. Do not add broad GitHub Actions CIDRs as an IP
  allowlist.
- Do not add AKS, Kubernetes, Argo CD, Helm, or Key Vault resources until the
  user re-enables that phase.

## Secrets

- Never read, print, commit, or otherwise expose service-principal values.
- CI uses the `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_TENANT_ID`, and
  `ARM_SUBSCRIPTION_ID` repository secrets.
- Prefer GitHub OIDC when the user authorizes migration away from the service
  principal secret.
