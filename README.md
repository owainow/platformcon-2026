# The Death of the IDP — PlatformCon 2026

**Meet developers where they are and realize your platform engineering investment.**

> Platform engineering often falls short not due to a lack of standards, but because developers must leave their workflow to access them. This demo shows how AI assistants, grounded in organisational knowledge via MCP (Model Context Protocol), surface approved patterns and practices directly in the developer's IDE — without custom training, repo restructuring, or new platforms.

**Speaker:** Owain Osborne-Walsh · Senior Solution Engineer, Microsoft

---

## What This Demo Shows

A developer builds a complete API service without leaving VS Code. GitHub Copilot, connected to the organisation's knowledge repositories via MCP, automatically:

1. **Discovers** existing shared libraries and services from a Backstage catalog
2. **Applies** org-approved authentication, logging, and API design patterns from ADO and GitHub repos
3. **Scaffolds** a new service using a Backstage template
4. **Registers** the service in the Backstage catalog — closing the full development loop

Three knowledge sources, zero portal visits:

```
┌──────────────────────────────────────────────────────────┐
│                   VS Code + Copilot                       │
│                                                           │
│  ┌───────────┐   ┌────────────┐   ┌───────────────────┐  │
│  │ ADO MCP   │   │ GitHub MCP │   │ Backstage MCP     │  │
│  │ Server    │   │ Server     │   │ Server            │  │
│  └─────┬─────┘   └─────┬──────┘   └────────┬──────────┘  │
│        │               │                    │             │
│  ┌─────▼─────┐   ┌─────▼──────┐   ┌────────▼──────────┐  │
│  │ ADO Org   │   │ GitHub     │   │ Backstage         │  │
│  │ • Repos   │   │ • Repos    │   │ • Catalog         │  │
│  │ • Wikis   │   │            │   │ • Scaffolder      │  │
│  └───────────┘   └────────────┘   └───────────────────┘  │
│                                                           │
│  ┌────────────────────────────────────────────────────┐   │
│  │  .github/copilot-instructions.md                    │   │
│  │  "Search org repos, wikis & catalog before answering" │   │
│  └────────────────────────────────────────────────────┘   │
└──────────────────────────────────────────────────────────┘
```

---

## Repository Structure

```
├── .github/
│   └── copilot-instructions.md    # "Search first" directive for Copilot
├── .vscode/
│   └── mcp.json                   # MCP server connections (ADO + GitHub + Backstage)
├── ado-content/                   # Content pushed to Azure DevOps repos
│   ├── platform-stdlib/           # Shared libraries (logging, auth, retry)
│   ├── infra-modules/             # Approved Terraform/Bicep modules
│   ├── security-standards/        # Security guidelines
│   └── wiki/                      # Wiki pages (standards, ADRs, policies)
├── github-content/                # Content pushed to GitHub repos
│   ├── api-design-standards/      # REST API conventions + reference implementation
│   ├── terraform-modules/         # Terraform modules with HCL source
│   └── onboarding-guide/          # Developer onboarding + architecture patterns
├── setup-ado.ps1                  # Script to push content to ADO via REST API
└── setup-github.ps1               # Script to create GitHub repos and push content
```

---

## Prerequisites

- **VS Code** with GitHub Copilot (Chat + Agent mode)
- **Azure DevOps** organisation with [Code Search extension](https://marketplace.visualstudio.com/items?itemName=ms.vss-code-search) installed
- **GitHub** account (for GitHub MCP + scaffolded repos)
- **Azure CLI** authenticated (`az login`)
- **GitHub CLI** authenticated (`gh auth login`)
- **Node.js** 20+
- **Backstage** instance (scaffolded separately — see below)

---

## Quick Setup

### 1. Azure DevOps

Create 3 projects in your ADO org: `platform-stdlib`, `infra-modules`, `security-standards`. Then:

```powershell
.\setup-ado.ps1 -Org <your-ado-org>
```

This creates repos, pushes content, and creates wiki pages via the ADO REST API.

### 2. GitHub

```powershell
.\setup-github.ps1 -Owner <your-github-username> -Visibility private
```

Creates 3 private repos with standards, modules, and onboarding content.

### 3. Backstage (optional but recommended)

Scaffold a Backstage instance alongside this repo:

```powershell
cd ..; npx @backstage/create-app@latest  # creates "platformcon-backstage"
```

Then:
- Copy `catalog-entities.yaml` into the Backstage root (pre-created for this demo)
- Configure `app-config.yaml` with a static auth token and catalog location
- Clone + build the [Backstage MCP server](https://github.com/oopsmyops/backstage-mcp)
- Start Backstage: `$env:GITHUB_TOKEN = (gh auth token); npx backstage-cli repo start`

### 4. Open this workspace in VS Code

The MCP servers auto-connect when you open Copilot chat:
- **ADO** — searches repos and wikis across all ADO projects
- **GitHub** — searches GitHub repos via Copilot's built-in MCP
- **Backstage** — queries the catalog, runs templates, registers services

---

## The Three Config Files

This is the entire platform engineering effort:

| File | Purpose | Lines |
|------|---------|-------|
| `.github/copilot-instructions.md` | Tells Copilot to search org repos/wikis/catalog before answering | ~50 |
| `.vscode/mcp.json` | Connects Copilot to ADO, GitHub, and Backstage MCP servers | ~30 |
| `catalog-entities.yaml` (Backstage) | Registers your services in the Backstage catalog | ~170 |

---

## Demo Flow

### 1. Show the Config
Open `copilot-instructions.md` and `mcp.json` to show the audience what makes this work.

### 2. Discover What Exists
> *"What shared libraries, services and infrastructure modules does our organisation have available? Are there any templates for creating new services?"*

### 3. Build a Real API
> *"I need to build a new order management API in Node.js using Express. Create the full project with CRUD endpoints for orders at /api/v1/orders. Use our organisation's approved authentication, logging, and error handling patterns. Search our org's repos and standards first."*

### 4. Scaffold & Register
> *"Use the Organisation API Service template to scaffold and register this as order-service owned by the orders-team. Create it in the owainow GitHub org."*

### 5. Verify the Loop
> *"Confirm the order-service is in our catalog. Who owns it and what system does it belong to?"*

---

## ADO Content

| Project | Repo | Content |
|---------|------|---------|
| platform-stdlib | logging-wrapper | Structured logging wrapper (Winston + correlation IDs) |
| platform-stdlib | auth-middleware | Entra ID JWT validation middleware |
| platform-stdlib | retry-handler | Circuit breaker + exponential backoff |
| infra-modules | terraform-aks | Approved AKS Terraform module |
| infra-modules | bicep-container-apps | Approved Container Apps Bicep module |
| security-standards | api-security-guidelines | Security compliance checklist |

**Wiki pages** (security-standards project):
- API Security Standards
- Data Classification Policy
- ADR-001: Circuit Breaker Pattern

## GitHub Content

| Repo | Content |
|------|---------|
| api-design-standards | REST API conventions + TypeScript reference implementation |
| terraform-modules | HCL modules: azure-naming, azure-monitoring, azure-acr |
| onboarding-guide | Developer setup guide + architecture patterns |

---

## Key Takeaway

> *"The IDP isn't dead as a concept — it's dead as a destination. The platform becomes an ambient layer. Developers never leave VS Code, but every answer is grounded in your org's approved patterns."*

---

## Links

- [Blog: Search Less, Build More](https://techcommunity.microsoft.com/blog/appsonazureblog/search-less-build-more-inner-sourcing-with-github-copilot-and-ado-mcp-server/4454560)
- [Azure DevOps MCP Server](https://github.com/nicepkg/azure-devops-mcp)
- [GitHub MCP Server](https://github.com/github/github-mcp-server)
- [Backstage MCP Server](https://github.com/oopsmyops/backstage-mcp)
- [Model Context Protocol](https://modelcontextprotocol.io/)

---

## Step 5: Recording Tips

1. **Pre-test all prompts** — run each scenario at least twice before recording
2. **Zoom into Copilot chat** — viewers need to read the tool calls and responses
3. **Narrate the tool calls** — "Notice it's searching across three different ADO projects..."
4. **Split view briefly** — show the source repo to prove it's real org code
5. **Have fallback clips** — record each scenario separately in case of issues
6. **Close unnecessary panels** — keep VS Code clean, just editor + chat

---

## File Structure

```
platformcon-demo/
├── README.md                          # This file
├── .vscode/
│   └── mcp.json                       # MCP server config (ADO + GitHub)
├── .github/
│   └── copilot-instructions.md        # Search-first Copilot instructions
├── ado-content/
│   ├── platform-stdlib/
│   │   ├── logging-wrapper/           # Standardised logging package
│   │   ├── auth-middleware/           # Entra ID auth middleware
│   │   └── retry-handler/            # Circuit breaker / retry pattern
│   ├── infra-modules/
│   │   ├── terraform-aks/            # Approved AKS module
│   │   └── bicep-container-apps/     # Approved Container Apps module
│   ├── security-standards/
│   │   └── api-security-guidelines/  # API security standards
│   └── wiki/
│       ├── api-security-standards.md
│       ├── data-classification-policy.md
│       └── adr-001-circuit-breaker.md
└── github-content/
    ├── api-design-standards/          # OpenAPI conventions
    ├── terraform-modules/             # Additional IaC modules
    └── onboarding-guide/              # New developer guide
```

---

## Cleanup

After the demo recording:
- ADO projects can remain (useful for future demos)
- GitHub repos can be made private or deleted
- No Azure resources are created for this demo
