# API Design Standards

Organisation-wide conventions for designing and building REST APIs. All teams **must** follow these standards for consistency, discoverability, and maintainability across services.

## Versioning

- Use **URL path versioning**: `/api/v1/resources`
- Major version only in the URL — breaking changes require a new major version
- Support the current and previous major version simultaneously (minimum 6 months overlap)
- Deprecation: add `Sunset` header with retirement date

```
GET /api/v1/users/123
Sunset: Sat, 01 Mar 2026 00:00:00 GMT
```

## URL Conventions

- Use **kebab-case** for URL paths: `/api/v1/user-profiles`
- Use **plural nouns** for resource collections: `/users`, `/orders`
- Nest sub-resources max 2 levels: `/users/123/orders` (not `/users/123/orders/456/items/789`)
- Use query parameters for filtering: `/users?role=admin&status=active`
- Use query parameters for pagination: `/users?page=2&pageSize=20`

## HTTP Methods

| Method | Usage | Idempotent | Response |
|--------|-------|------------|----------|
| `GET` | Read resource(s) | Yes | `200 OK` |
| `POST` | Create resource | No | `201 Created` + `Location` header |
| `PUT` | Replace resource | Yes | `200 OK` or `204 No Content` |
| `PATCH` | Partial update | No | `200 OK` |
| `DELETE` | Remove resource | Yes | `204 No Content` |

## Request/Response Format

- Content-Type: `application/json`
- Use **camelCase** for JSON property names
- Include `x-correlation-id` header in all requests/responses
- Dates in **ISO 8601** format: `2025-11-15T10:30:00Z`

### Success Response

```json
{
  "data": {
    "id": "usr-123",
    "name": "Jane Smith",
    "email": "jane@example.com",
    "createdAt": "2025-11-15T10:30:00Z"
  }
}
```

### Collection Response

```json
{
  "data": [
    { "id": "usr-123", "name": "Jane Smith" },
    { "id": "usr-456", "name": "John Doe" }
  ],
  "pagination": {
    "page": 1,
    "pageSize": 20,
    "totalItems": 42,
    "totalPages": 3
  }
}
```

### Error Response

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "The 'email' field is required",
    "target": "email",
    "details": [],
    "correlationId": "req-abc-123"
  }
}
```

## Standard Error Codes

| HTTP Status | Error Code | When |
|-------------|-----------|------|
| 400 | `VALIDATION_ERROR` | Invalid input |
| 401 | `UNAUTHORIZED` | Missing/invalid auth |
| 403 | `FORBIDDEN` | Valid auth, insufficient permission |
| 404 | `NOT_FOUND` | Resource doesn't exist |
| 409 | `CONFLICT` | State conflict (e.g. duplicate) |
| 422 | `UNPROCESSABLE_ENTITY` | Valid syntax but semantic error |
| 429 | `RATE_LIMITED` | Too many requests |
| 500 | `INTERNAL_ERROR` | Unexpected server error |

## Health Endpoints

All services must expose:

| Endpoint | Auth | Purpose |
|----------|------|---------|
| `GET /health` | None | Liveness — is the process running? |
| `GET /ready` | None | Readiness — can it serve traffic? |

## OpenAPI Specification

- Every API must have an OpenAPI 3.0+ spec in `/docs/openapi.yaml`
- Spec must be kept in sync with implementation
- Use the spec for client SDK generation
- Publish specs to the shared API catalogue
