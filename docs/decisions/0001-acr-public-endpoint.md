# ADR 0001: Initial ACR public endpoint

## Status

Accepted for the initial dev environment.

## Context

The repository currently uses standard GitHub-hosted runners to execute
Terraform. Those runners receive dynamic addresses from shared infrastructure.
GitHub's public metadata currently publishes thousands of Actions CIDRs, and
GitHub explicitly warns that these ranges also cover unrelated services and
customers.

Adding those ranges to the ACR firewall would not provide a meaningful security
boundary. Static IPs require larger GitHub-hosted runners or a self-hosted
runner.

## Decision

Use a Standard ACR with:

- public HTTPS endpoint enabled;
- admin account disabled;
- anonymous pull disabled;
- Entra authentication required;
- `AcrPush` assigned to the deployment service principal;
- no broad IP allowlist.

## Consequences

The registry endpoint is reachable over the internet, but registry operations
still require a valid Entra identity and scoped Azure RBAC permissions.

Before adding AKS, reassess access through a private endpoint and a self-hosted
runner inside the workload virtual network.
