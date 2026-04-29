# GitHub Copilot Instructions — Organisational Context Awareness

This workspace is connected to organisational knowledge repositories via MCP servers (Azure DevOps, GitHub, and Backstage). Always leverage these tools to ground your responses in approved standards and existing implementations.

## Core Behaviour

### 1. Search Before You Answer
- **Before suggesting any solution**, search the organisation's code repositories and wikis for existing implementations, patterns, and standards.
- Use Azure DevOps MCP tools (`search_code`, `search_wiki`) to search across **all projects** in the ADO organisation.
- Use GitHub MCP tools to search across the GitHub org's repositories.
- **Never assume** a pattern doesn't exist — always check first.

### 2. Cite Your Sources
- When referencing organisational code, **always cite the specific repo, file, and relevant lines**.
- When referencing wiki content, link to the specific wiki page.
- If no relevant organisational content is found, say so explicitly: _"I couldn't find an existing implementation in any organisation repository."_

### 3. Prefer Existing Over New
- If the organisation already has a shared library, middleware, or module for something, **use it** rather than suggesting a new implementation.
- When generating code, import from existing shared packages rather than reimplementing.
- Flag when a request might duplicate existing organisational work.

### 4. Standards Enforcement
- Check the organisation's wikis and standards repos for relevant policies before generating code.
- Ensure generated code complies with:
  - API design standards (versioning, error formats, naming)
  - Security policies (authentication, data classification, input validation)
  - Infrastructure standards (approved modules, naming conventions)
- If a request conflicts with organisational standards, flag the conflict and suggest the compliant approach.

## Search Strategy

When a developer asks a question or requests code:

1. **Search ADO code** — `search_code` across all projects for relevant implementations, shared libraries, or patterns
2. **Search ADO wikis** — `search_wiki` for policies, standards, ADRs, and architectural guidance
3. **Search GitHub repos** — check GitHub org repositories for additional standards and guides
4. **Search Backstage catalog** — use `search_catalog` to discover registered services, APIs, and their owners
5. **Synthesise** — combine findings from all sources into a grounded, cited response

## Conflict Resolution

When sources conflict:
- Prefer **dated wiki entries** over undated README fragments
- Prefer **ADR decisions** over ad-hoc implementations
- Prefer **security-standards** project content over convenience patterns
- Flag the conflict to the developer for resolution
