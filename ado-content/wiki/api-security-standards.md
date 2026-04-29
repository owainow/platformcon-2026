# API Security Standards

**Last Updated:** 2025-11-15
**Owner:** Platform Security Team
**Status:** Approved

## Authentication

All APIs **must** use Microsoft Entra ID (formerly Azure AD) for authentication. No API key-only authentication is permitted for production services.

### Required Configuration
- Use MSAL libraries for token acquisition
- Validate JWT tokens on every request
- Require `Bearer` token in the `Authorization` header
- Validate `iss`, `aud`, `exp`, and `nbf` claims

### Token Validation Example
```typescript
import { validateToken } from '@org/auth-middleware';

app.use(validateToken({
  tenantId: process.env.AZURE_TENANT_ID,
  clientId: process.env.AZURE_CLIENT_ID,
  requiredScopes: ['api://myapp/.default']
}));
```

> **Note:** Use the shared `@org/auth-middleware` package from the `platform-stdlib` project. Do not implement custom token validation.

## Authorisation

- Use role-based access control (RBAC) with Entra ID app roles
- Define roles in the app registration manifest
- Check roles via the `roles` claim in the JWT
- Never hardcode role checks to specific user IDs

## Input Validation

- Validate all input at the API boundary
- Use schema validation (Zod, Joi, or JSON Schema)
- Reject requests with unexpected fields (`additionalProperties: false`)
- Sanitise string inputs to prevent injection attacks

## Rate Limiting

- All public-facing APIs must implement rate limiting
- Default: 100 requests per minute per client
- Use `429 Too Many Requests` with `Retry-After` header
- Rate limit by client ID (from JWT), not by IP address

## CORS

- Never use `Access-Control-Allow-Origin: *` in production
- Explicitly list allowed origins
- Restrict allowed methods to those the API actually supports

## Logging

- **Never log** tokens, passwords, PII, or request bodies containing sensitive data
- Log: request method, path, status code, duration, correlation ID
- Use the shared `@org/logger` package for consistent structured logging
- All logs must include a correlation ID (`x-correlation-id` header)

## Error Responses

All error responses must follow this format:

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Human-readable description",
    "target": "fieldName",
    "details": [],
    "correlationId": "abc-123-def"
  }
}
```

Do not expose stack traces or internal error details in production responses.
