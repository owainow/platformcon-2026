# Local Development Setup

Step-by-step guide to get your dev environment ready.

## Prerequisites

- **Node.js** 20 LTS — install via [nvm](https://github.com/nvm-sh/nvm) or [fnm](https://github.com/Schniz/fnm)
- **Azure CLI** — `winget install Microsoft.AzureCLI` / `brew install azure-cli`
- **Terraform** 1.6+ — `winget install Hashicorp.Terraform` / `brew install terraform`
- **Docker Desktop** or **Podman** for containerised services
- **VS Code** with the following extensions:
  - GitHub Copilot
  - Azure Tools
  - ESLint
  - Prettier

## Authentication

### Azure

```bash
az login
az account set --subscription "Development"
```

### Azure DevOps

```bash
# For CLI access
az devops configure --defaults organization=https://dev.azure.com/YOUR_ORG
```

### GitHub

```bash
gh auth login
```

## Shared Libraries

All services should use our shared libraries from the `platform-stdlib` ADO project:

| Package | Purpose | Install |
|---------|---------|---------|
| `@org/logger` | Structured logging | `npm install @org/logger` |
| `@org/auth-middleware` | JWT validation + RBAC | `npm install @org/auth-middleware` |
| `@org/retry-handler` | Circuit breaker + retries | `npm install @org/retry-handler` |

> **Do not** use raw `console.log`, `winston`, or `pino` directly. Use `@org/logger` which wraps them with our correlation ID and classification standards.

## Infrastructure

Use the approved Terraform modules from our `terraform-modules` GitHub repo and `infra-modules` ADO project:

```hcl
module "naming" {
  source      = "git::https://github.com/owainow/terraform-modules//modules/azure-naming"
  project     = "my-new-service"
  environment = "dev"
  location    = "uksouth"
}

module "monitoring" {
  source      = "git::https://github.com/owainow/terraform-modules//modules/azure-monitoring"
  project     = "my-new-service"
  environment = "dev"
  alert_email = "my-team@company.com"
}
```

## Code Review Checklist

Before submitting a PR, verify:

- [ ] Uses `@org/logger` for all logging
- [ ] Uses `@org/auth-middleware` for API authentication
- [ ] API follows [API Design Standards](https://github.com/owainow/api-design-standards)
- [ ] Error responses use the standard error format
- [ ] Infrastructure uses approved Terraform/Bicep modules
- [ ] No secrets in code — use Key Vault references
- [ ] Data classification labels applied per the Data Classification Policy
