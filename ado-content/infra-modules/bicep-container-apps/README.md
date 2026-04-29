# Approved Container Apps Bicep Module

Standardised Azure Container Apps deployment. **Use this module for all containerised workloads** that don't require Kubernetes-level control.

## Usage

```bicep
module containerApp 'br:orgacr.azurecr.io/bicep/container-apps:v1.3' = {
  name: 'my-service-deploy'
  params: {
    appName: 'my-service'
    environment: 'dev'
    location: 'uksouth'
    containerImage: 'orgacr.azurecr.io/my-service:latest'
    targetPort: 3000
    cpu: '0.5'
    memory: '1Gi'
    minReplicas: 0
    maxReplicas: 5
    envVars: [
      { name: 'NODE_ENV', value: 'production' }
    ]
  }
}
```

## Features

- Log Analytics + Application Insights pre-configured
- Health probes (liveness + readiness) with sensible defaults
- HTTP scaling rules included
- Managed identity assigned automatically
- Ingress with TLS termination
- Environment-aware scaling (prod: min 2 replicas)

## Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `appName` | string | required | Application name |
| `environment` | string | `'dev'` | `dev`, `staging`, or `prod` |
| `location` | string | required | Azure region |
| `containerImage` | string | required | Full ACR image path with tag |
| `targetPort` | int | `3000` | Container port |
| `cpu` | string | `'0.5'` | CPU allocation |
| `memory` | string | `'1Gi'` | Memory allocation |
| `minReplicas` | int | `0` | Minimum instances |
| `maxReplicas` | int | `5` | Maximum instances |

## Naming Convention

Resources follow the org standard:
- Container App: `{appName}-{environment}`
- Environment: `cae-{appName}-{environment}`
- Log Analytics: `log-{appName}-{environment}`
- App Insights: `ai-{appName}-{environment}`
