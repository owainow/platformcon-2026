# API Security Guidelines

This repository contains the organisation's API security requirements. All teams building APIs **must** comply with these standards.

## Summary

1. **Authentication** — Entra ID only. Use `@org/auth-middleware`. No API keys in production.
2. **Authorisation** — RBAC via app roles in JWT. No hardcoded user checks.
3. **Input validation** — Schema validation on all inputs. Reject unexpected fields.
4. **Rate limiting** — 100 req/min per client. Use `429` with `Retry-After`.
5. **Error responses** — Standard error envelope. No stack traces in production.
6. **Logging** — Use `@org/logger`. Never log tokens or PII.
7. **CORS** — Explicit origin allowlist. Never `*` in production.
8. **TLS** — 1.2+ required. No HTTP endpoints.

## Full Standards

See the [API Security Standards wiki page](wiki/api-security-standards) for the complete policy.

## Compliance Checklist

Before going to production, ensure:

- [ ] `@org/auth-middleware` is installed and configured
- [ ] All endpoints validate input schemas
- [ ] Rate limiting is enabled
- [ ] Error responses use the standard format
- [ ] `@org/logger` is used (no `console.log`)
- [ ] CORS origins are explicitly configured
- [ ] Health endpoint (`/health`) is unauthenticated
- [ ] Readiness endpoint (`/ready`) is unauthenticated
- [ ] No secrets in environment variables that could leak to logs
