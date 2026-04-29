# New Developer Onboarding Guide

Welcome! This guide will get you productive in your first week.

## Day 1: Environment Setup

### 1. Install Required Tools

```bash
# Core tools
brew install azure-cli           # or winget install Microsoft.AzureCLI
brew install gh                  # GitHub CLI
brew install node@22             # Node.js LTS
brew install terraform           # IaC

# VS Code extensions (required)
code --install-extension GitHub.copilot
code --install-extension GitHub.copilot-chat
code --install-extension ms-azuretools.vscode-azureresourcegroups
```

### 2. Authenticate

```bash
az login                         # Azure
gh auth login                    # GitHub
```

### 3. Configure Copilot

All repos include a `.github/copilot-instructions.md` file and `.vscode/mcp.json` for connecting to organisational tools. Copilot will automatically use these to ground its suggestions in org standards.

**Key MCP servers available:**
- **Azure DevOps** — searches code, wikis, and work items across the org
- **GitHub** — searches org repositories for patterns and examples

## Day 2: Understand the Standards

### Shared Libraries

Before writing new code, check if a shared library already exists:

| Package | Location | Purpose |
|---------|----------|---------|
| `@org/logger` | ADO: `platform-stdlib/logging-wrapper` | Structured logging |
| `@org/auth-middleware` | ADO: `platform-stdlib/auth-middleware` | Entra ID JWT validation |
| `@org/retry-handler` | ADO: `platform-stdlib/retry-handler` | Circuit breaker / retries |

**Or just ask Copilot:** _"Does the org have a shared logging library?"_ — it will search and find it.

### Key Standards Documents

| Document | Location | What it covers |
|----------|----------|----------------|
| API Design Standards | GitHub: `api-design-standards` | REST conventions, error formats, versioning |
| API Security Standards | ADO Wiki: `security-standards` | Auth, input validation, rate limiting |
| Data Classification | ADO Wiki: `security-standards` | Data handling requirements |
| Architecture Decisions | ADO Wiki: `security-standards/ADRs` | Why we chose specific patterns |

### Infrastructure

- **Terraform modules** — GitHub: `terraform-modules` + ADO: `infra-modules`
- **Bicep modules** — ADO: `infra-modules/bicep-container-apps`
- **Naming convention** — see `terraform-modules` README for the full reference

## Day 3: Build Something

### Starting a New Service

1. Ask Copilot: _"I need to create a new Node.js microservice with auth and logging. What should I use?"_
2. Copilot will search the org repos and suggest using the shared libraries
3. Follow the generated code — it will reference the correct packages and patterns

### Your First PR Checklist

- [ ] Uses `@org/logger` (not `console.log`)
- [ ] Uses `@org/auth-middleware` for auth (not custom JWT validation)
- [ ] Follows API Design Standards (naming, error format, versioning)
- [ ] Has `/health` and `/ready` endpoints
- [ ] OpenAPI spec in `/docs/openapi.yaml`
- [ ] Tests pass locally

## Getting Help

- **Ask Copilot first** — it knows about our org's code and standards
- **#platform-engineering** Slack channel for infrastructure questions
- **#dev-standards** Slack channel for coding standards questions
- Open an issue in the relevant shared library repo for bugs
