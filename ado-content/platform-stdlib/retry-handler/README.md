# @org/retry-handler — Circuit Breaker & Retry Pattern

Shared resilience library implementing the circuit breaker pattern for external service calls. **All services must use this package** for external HTTP calls — see [ADR-001](wiki/adr-001-circuit-breaker) for rationale.

## Installation

```bash
npm install @org/retry-handler
```

## Quick Start

```typescript
import { createCircuitBreaker } from '@org/retry-handler';

const paymentBreaker = createCircuitBreaker({
  name: 'payment-service',
  failureThreshold: 5,
  cooldownMs: 30000,
  timeoutMs: 5000,
});

// All calls go through the breaker
const result = await paymentBreaker.execute(() =>
  fetch('https://payment-api.internal/charge', {
    method: 'POST',
    body: JSON.stringify({ amount: 100 }),
  })
);
```

## Circuit States

```
    ┌──────────┐  failure count   ┌──────────┐
    │  CLOSED  │ ──── >= N ────► │   OPEN   │
    │(normal)  │                  │(rejecting)│
    └────▲─────┘                  └─────┬────┘
         │                              │
    probe succeeds              cooldown expires
         │                              │
    ┌────┴─────┐                  ┌─────▼────┐
    │          │ ◄─── probe ──── │HALF-OPEN │
    │          │                  │(testing)  │
    └──────────┘                  └──────────┘
```

## Configuration

| Option | Default | Description |
|--------|---------|-------------|
| `name` | required | Circuit name (used in metrics/logs) |
| `failureThreshold` | `5` | Failures before opening |
| `cooldownMs` | `30000` | Time in open state before half-open |
| `timeoutMs` | `5000` | Per-request timeout |
| `maxRetries` | `3` | Retries before counting as failure |
| `retryBackoff` | `exponential` | `exponential` or `linear` |
| `onStateChange` | — | Callback for monitoring state transitions |

## Events & Monitoring

```typescript
const breaker = createCircuitBreaker({
  name: 'inventory-service',
  onStateChange: (from, to, stats) => {
    logger.warn(`Circuit ${stats.name}: ${from} → ${to}`, {
      failures: stats.failureCount,
      successes: stats.successCount,
    });
    // Emit metric to App Insights
    metrics.trackEvent('CircuitStateChange', { circuit: stats.name, from, to });
  },
});
```

## Fallback Responses

```typescript
const result = await breaker.execute(
  () => fetch('https://inventory.internal/stock'),
  { fallback: () => ({ stock: 'unknown', cached: true }) }
);
```

## Standards Compliance

- Implements [ADR-001: Circuit Breaker Pattern](wiki/adr-001-circuit-breaker)
- Default configuration approved by Architecture Review Board
- Logs via `@org/logger` for consistent structured output
