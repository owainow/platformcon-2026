# @org/logger — Organisational Logging Wrapper

Standardised structured logging for all Node.js services. **This is the approved logging solution** — do not use `console.log` or raw `winston`/`pino` in production services.

## Installation

```bash
npm install @org/logger
```

## Quick Start

```typescript
import { createLogger } from '@org/logger';

const logger = createLogger({ service: 'my-service' });

logger.info('User registered', { userId: 'abc-123', plan: 'premium' });
logger.error('Payment failed', { orderId: 'ord-456', error: err.message });
```

## Features

- **Structured JSON output** — every log line is a parseable JSON object
- **Correlation ID propagation** — automatically picks up `x-correlation-id` from Express request headers
- **Sensitive field redaction** — PII fields are automatically masked in log output
- **Azure Application Insights integration** — logs are forwarded to App Insights when `APPLICATIONINSIGHTS_CONNECTION_STRING` is set
- **Log levels** — `debug`, `info`, `warn`, `error` (default: `info`)

## Configuration

| Env Variable | Default | Description |
|-------------|---------|-------------|
| `LOG_LEVEL` | `info` | Minimum log level |
| `SERVICE_NAME` | `unknown` | Service name in log entries |
| `APPLICATIONINSIGHTS_CONNECTION_STRING` | — | Enables App Insights forwarding |
| `REDACT_FIELDS` | `password,token,secret,authorization` | Comma-separated fields to redact |

## Output Format

```json
{
  "timestamp": "2025-11-15T10:30:00.000Z",
  "level": "info",
  "service": "user-service",
  "message": "User registered",
  "correlationId": "req-abc-123",
  "data": {
    "userId": "abc-123",
    "plan": "premium"
  }
}
```

## Express Middleware

```typescript
import { createLogger, requestLogger } from '@org/logger';

const logger = createLogger({ service: 'api-gateway' });

// Logs every request with method, path, status, duration
app.use(requestLogger(logger));
```

## Standards Compliance

- Meets **Data Classification Policy Level 2** (Internal) logging requirements
- Automatically redacts Level 4 (Restricted) fields
- Includes correlation ID for distributed tracing (required by API Security Standards)
