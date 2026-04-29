# Shared Terraform Modules

Additional Infrastructure-as-Code modules maintained by the platform team. These complement the modules in Azure DevOps (`infra-modules` project).

## Available Modules

### `azure-naming`

Generates consistent Azure resource names following the org convention.

```hcl
module "naming" {
  source      = "./modules/azure-naming"
  project     = "my-service"
  environment = "dev"
  location    = "uksouth"
}

# Use: module.naming.resource_group   → "rg-my-service-dev"
# Use: module.naming.container_app    → "my-service-dev"
# Use: module.naming.log_analytics    → "log-my-service-dev"
# Use: module.naming.app_insights     → "ai-my-service-dev"
# Use: module.naming.key_vault        → "kv-my-service-dev"
```

### `azure-monitoring`

Standard monitoring stack: Log Analytics + App Insights + alerts.

```hcl
module "monitoring" {
  source      = "./modules/azure-monitoring"
  project     = "my-service"
  environment = "dev"
  location    = "uksouth"

  alert_email = "team@company.com"
  
  # Optional: custom alert rules
  custom_alerts = [
    {
      name        = "high-error-rate"
      query       = "requests | where resultCode >= 500 | summarize count() by bin(timestamp, 5m)"
      threshold   = 10
      severity    = 2
    }
  ]
}
```

### `azure-container-registry`

Shared ACR with geo-replication and vulnerability scanning.

```hcl
module "acr" {
  source         = "./modules/azure-container-registry"
  name           = "orgsharedacr"
  location       = "uksouth"
  sku            = "Premium"
  
  enable_scanning = true
  geo_replications = ["northeurope"]
}
```

## Naming Convention Reference

| Resource | Pattern | Example |
|----------|---------|---------|
| Resource Group | `rg-{project}-{env}` | `rg-my-service-dev` |
| Container App | `{project}-{env}` | `my-service-dev` |
| Container Env | `cae-{project}-{env}` | `cae-my-service-dev` |
| Key Vault | `kv-{project}-{env}` | `kv-my-service-dev` |
| App Insights | `ai-{project}-{env}` | `ai-my-service-dev` |
| Log Analytics | `log-{project}-{env}` | `log-my-service-dev` |
| ACR | `{org}acr` | `contosoacr` |

## Contribution

To propose a new shared module:
1. Open an issue in this repo with the module spec
2. Get Architecture Review Board approval
3. Submit a PR following the module template
4. Module must include: README, examples, tests (Terratest)
