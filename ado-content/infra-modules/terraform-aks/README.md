# Approved AKS Terraform Module

Standardised Azure Kubernetes Service module. **Use this module for all new AKS deployments** — do not create custom AKS configurations.

## Usage

```hcl
module "aks" {
  source = "git::https://dev.azure.com/org/infra-modules/_git/terraform-aks?ref=v2.1.0"

  cluster_name        = "my-service-dev"
  resource_group_name = "rg-my-service-dev"
  location            = "uksouth"
  kubernetes_version  = "1.29"
  
  default_node_pool = {
    vm_size    = "Standard_D4s_v5"
    node_count = 3
    zones      = ["1", "2", "3"]
  }

  enable_monitoring    = true
  log_analytics_id     = module.monitoring.workspace_id
  enable_defender      = true
  network_plugin       = "azure"
  network_policy       = "calico"
  
  tags = local.common_tags
}
```

## Features

- Azure CNI networking with Calico network policies (default)
- Azure Monitor integration with Container Insights
- Microsoft Defender for Containers enabled by default
- Managed identity (no service principals)
- Availability zone spread for node pools
- Auto-scaling with configurable min/max
- Azure Key Vault CSI driver pre-configured
- OIDC issuer enabled for workload identity

## Required Variables

| Variable | Type | Description |
|----------|------|-------------|
| `cluster_name` | string | AKS cluster name |
| `resource_group_name` | string | Target resource group |
| `location` | string | Azure region |
| `kubernetes_version` | string | K8s version (see approved list) |

## Approved Kubernetes Versions

- `1.29` (recommended)
- `1.28` (supported)

Older versions are not permitted. Upgrade path documentation is in the `infra-modules` wiki.
