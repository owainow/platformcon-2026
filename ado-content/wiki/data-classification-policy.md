# Data Classification Policy

**Last Updated:** 2025-09-20
**Owner:** Information Security Office
**Status:** Approved

## Classification Levels

| Level | Label | Description | Examples |
|-------|-------|-------------|----------|
| 1 | **Public** | Information intentionally made available to the public | Marketing content, public API docs |
| 2 | **Internal** | General business information not intended for public release | Internal wikis, team communications |
| 3 | **Confidential** | Sensitive business information requiring access control | Financial data, customer lists, contracts |
| 4 | **Restricted** | Highly sensitive data with strict regulatory requirements | PII, payment data, health records, credentials |

## Handling Requirements

### Level 3 — Confidential
- Encrypt at rest (AES-256) and in transit (TLS 1.2+)
- Access restricted to authorised personnel via RBAC
- Audit logging required for all access
- Must not be stored in logs, error messages, or telemetry

### Level 4 — Restricted
- All Level 3 requirements plus:
- Data masking required in non-production environments
- Column-level encryption in databases
- Annual access review required
- Data retention policy must be defined and enforced
- Breach notification plan must be documented

## Developer Guidelines

### In Code
- Never hardcode secrets, keys, or credentials — use Azure Key Vault
- Use the shared `@org/data-masking` utilities for test data
- Mark fields containing PII with `@sensitive` decorator/annotation
- Use parameterised queries — never string concatenation for SQL

### In APIs
- Classify every API endpoint's request/response payload
- Level 3+ data requires Entra ID authentication (no API keys)
- Log access to Level 3+ data with correlation IDs
- Implement field-level filtering based on user roles

### In Storage
- Use Azure-managed encryption keys for Level 1-3
- Use customer-managed keys (CMK) in Key Vault for Level 4
- Enable soft delete on all storage accounts and databases
- Configure geo-redundancy for Level 3+
