# @org/auth-middleware — Entra ID Authentication Middleware

Express.js middleware for validating Microsoft Entra ID (Azure AD) JWT tokens. **All APIs must use this middleware** — see [API Security Standards](wiki/api-security-standards) for policy.

## Installation

```bash
npm install @org/auth-middleware
```

## Quick Start

```typescript
import express from 'express';
import { validateToken, requireRoles } from '@org/auth-middleware';

const app = express();

// Validate JWT on all routes
app.use(validateToken({
  tenantId: process.env.AZURE_TENANT_ID!,
  clientId: process.env.AZURE_CLIENT_ID!,
}));

// Role-based access on specific routes
app.get('/admin/users', requireRoles(['Admin']), (req, res) => {
  // req.user contains the validated token claims
  res.json({ users: [] });
});

app.get('/api/profile', requireRoles(['User', 'Admin']), (req, res) => {
  res.json({ userId: req.user.oid, name: req.user.name });
});
```

## API

### `validateToken(options)`

Validates the Bearer token from the `Authorization` header.

| Option | Required | Description |
|--------|----------|-------------|
| `tenantId` | Yes | Entra ID tenant ID |
| `clientId` | Yes | App registration client ID |
| `requiredScopes` | No | Array of scopes to validate |
| `allowedTenants` | No | Multi-tenant: array of additional tenant IDs |

### `requireRoles(roles)`

Checks that the authenticated user has at least one of the specified app roles.

### `req.user`

After validation, the request object contains:

```typescript
interface AuthenticatedUser {
  oid: string;        // Object ID
  name: string;       // Display name
  email: string;      // Email (upn)
  roles: string[];    // App roles from the token
  tenantId: string;   // Tenant ID
  scopes: string[];   // Granted scopes
}
```

## Error Responses

| Status | Code | When |
|--------|------|------|
| 401 | `MISSING_TOKEN` | No Authorization header |
| 401 | `INVALID_TOKEN` | Token validation failed |
| 403 | `INSUFFICIENT_ROLE` | User lacks required role |
