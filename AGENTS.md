# AGENTS.md — AI Assistant Guidance

> Guidance for AI coding agents (Cursor, Copilot, Claude Code, etc.) working in this repository.
> See also: [.cursorrules](.cursorrules), [workflows/spec-driven/.cursorrules](workflows/spec-driven/.cursorrules)

## Project Overview

**Architecture Governance Factory** — A spec-driven workflow that turns RFPs (Requests for Proposal) into architecture and implementation. Flow: **RFP → Ingest (ASRs) → Design (HLD) → LLD → License → Build**. Code changes must update docs (upkeep).

- **Core workflow:** `workflows/spec-driven/` (01-ingest → 02-design → 03-lld → 04-license → 05-build)
- **Reference services:** `services/` (practice-platform, spring-boot-demo, api-python, api-java, angular-hybrid, etc.)
- **Infrastructure:** Terraform in `infrastructure/`, Kubernetes in `kubernetes/`

## Key Conventions

### Architecture

- **Hexagonal Architecture** per service (Domain, Ports, Adapters)
- **Zero-trust** security (mTLS, least privilege, encryption at rest/transit)
- **C4 model** for diagrams (Context → Container → Component)
- **ADRs** in `workflows/spec-driven/02-design/` — use [adr-template.md](docs/reference/adr-template.md)

### When You Change Code

- Update HLD (`02-design/hld.md`) if system/component boundaries change
- Update LLD (`03-lld/`) if data models, APIs, or interfaces change
- Add or supersede ADRs for significant decisions
- Update OpenAPI (`05-build/api/openapi.yaml`) if API contracts change
- PR template has an architecture upkeep checklist — fill it out

### Documentation Layout (Diátaxis)

- `docs/tutorials/` — Learning, step-by-step
- `docs/how-to/` — Task-oriented (add RFP, upkeep docs)
- `docs/reference/` — Technical reference (governance flow, constitution, ADR index)
- `docs/explanation/` — Concepts (C4, traceability, market practices)

## Dev Environment

```bash
# Run reference stack
docker compose up -d

# Validate (runs in CI)
bash scripts/validate-docs.sh
bash scripts/validate-openapi.sh
bash scripts/lint-markdown.sh

# Generate C4 diagrams (requires Docker)
bash scripts/generate-c4-diagrams.sh

# Terraform
cd infrastructure && terraform init && terraform validate
```

## AI-Generation Prompts

When generating architecture:

1. **Ingest:** Extract ASRs from RFP; follow `01-ingest/asrs-extracted.md` format
2. **Design:** Use C4 (Context, Container, Component); Hexagonal; create ADRs for key decisions
3. **LLD:** Per-component design; ports, data models, interfaces
4. **License:** Verify NIS2, ISO27001, GDPR before Build
5. **Build:** Terraform, OpenAPI, Dockerfile, K8s, application code

Reference: [docs/reference/GOVERNANCE-FLOW.md](docs/reference/GOVERNANCE-FLOW.md), [workflows/spec-driven/HOW-TO-GENERATE-ARCHITECTURE.md](workflows/spec-driven/HOW-TO-GENERATE-ARCHITECTURE.md)

## Principles (Constitution)

See [docs/reference/constitution.md](docs/reference/constitution.md) for the 15 principles. Do not contradict them when generating code or docs.
