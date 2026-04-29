# ADR-001: Circuit Breaker Pattern for External Service Calls

**Status:** Accepted
**Date:** 2025-07-10
**Deciders:** Platform Team, Architecture Review Board
**Category:** Resilience

## Context

Multiple teams independently implemented retry logic for external HTTP calls, resulting in:
- Inconsistent timeout and retry configurations across services
- Cascading failures during partner service outages (no circuit breaking)
- Difficult debugging — each team logged retries differently
- Three production incidents in Q2 2025 caused by retry storms

## Decision

We will adopt the **circuit breaker pattern** with a shared implementation in the `platform-stdlib/retry-handler` repository. All services making external HTTP calls **must** use this shared package rather than implementing custom retry/circuit breaker logic.

### Pattern Details
- **Closed state:** Requests pass through normally. Failures are counted.
- **Open state:** After threshold failures, all requests are immediately rejected with a fallback response. No calls to the downstream service.
- **Half-open state:** After a cooldown period, a single probe request is allowed through. If it succeeds, the circuit closes. If it fails, it reopens.

### Default Configuration
| Parameter | Default | Rationale |
|-----------|---------|-----------|
| Failure threshold | 5 failures in 30 seconds | Prevents retry storms |
| Cooldown period | 30 seconds | Gives downstream services recovery time |
| Timeout per request | 5 seconds | Prevents thread pool exhaustion |
| Max retries (before open) | 3 | Balances reliability vs. latency |
| Retry backoff | Exponential (100ms, 200ms, 400ms) | Reduces thundering herd |

## Consequences

### Positive
- Consistent resilience behaviour across all services
- Cascading failures are prevented by circuit breaking
- Centralised metrics and alerting on circuit state changes
- Reduced developer effort — use the shared package instead of DIY

### Negative
- Teams lose flexibility to tune retry behaviour per-service (mitigated by allowing config overrides)
- Additional dependency on `platform-stdlib` (mitigated by semantic versioning)

## Implementation

See: `platform-stdlib` project → `retry-handler` repository

```typescript
import { createCircuitBreaker } from '@org/retry-handler';

const breaker = createCircuitBreaker({
  name: 'payment-service',
  failureThreshold: 5,
  cooldownMs: 30000,
  timeoutMs: 5000
});

const result = await breaker.execute(() => 
  fetch('https://payment-api.internal/charge', { method: 'POST', body })
);
```
