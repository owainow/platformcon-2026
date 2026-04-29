# Architecture Patterns

## Service Architecture

All new services follow a containerised microservices pattern deployed to Azure Container Apps.

```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│   API GW /   │────▶│  Service A   │────▶│  Service B   │
│   APIM       │     │  (Container  │     │  (Container  │
│              │     │   App)       │     │   App)       │
└──────────────┘     └──────┬───────┘     └──────────────┘
                            │
                     ┌──────▼───────┐
                     │  PostgreSQL  │
                     │  Flexible    │
                     │  Server      │
                     └──────────────┘
```

## Communication Patterns

### Synchronous (HTTP)
- Service-to-service calls use the org's `@org/retry-handler` with circuit breaker
- Always set timeouts: 5s for internal calls, 30s max for external
- Include `x-correlation-id` in all requests

### Asynchronous (Events)
- Use Azure Service Bus for command/event messaging
- Topic naming: `{domain}.{entity}.{action}` (e.g., `orders.order.created`)
- All events must include a schema version field

## Observability

Every service must:
1. Use `@org/logger` with correlation IDs
2. Deploy the `azure-monitoring` Terraform module
3. Emit custom metrics for business KPIs
4. Set up alerts for error rate > 1% and p99 latency > 2s

## Security

- All APIs authenticated via Entra ID (see `@org/auth-middleware`)
- No service-to-service calls without managed identity
- All data classified per the Data Classification Policy (ADO wiki)
- PII must never appear in logs — use the logger's redaction feature
