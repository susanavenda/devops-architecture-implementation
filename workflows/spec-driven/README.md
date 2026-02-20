# Spec-Driven Architecture Factory

> RFP → Ingest → Design (HLD) → LLD → License → Build

Governance flow that turns an RFP into architecture and implementation using AI-assisted generation.

---

## Projects

| Project | Description |
|---------|-------------|
| [automation-platform/](automation-platform/) | Automation Platform 2025 — Cursus Bridge; AAP on OpenShift; ~20K machines |
| [secure-document-api/](secure-document-api/) | Secure Document Management API |

Each project has `01-ingest` → `05-build` stages. See project README for details.

---

## Workflow

```
01-ingest    → Extract ASRs from RFP
02-design    → HLD, C4 diagrams, ADRs
03-lld       → Per-component design, data models
04-license   → Compliance verification, License to Build
05-build     → Terraform, API, Docker, K8s, code
```

**Run C4 diagram generation:** `bash scripts/generate-c4-diagrams.sh` (from repo root)

---

## Docs & Guides

- [docs/](docs/) — [AI Generation](docs/AI-ARCHITECTURE-GENERATION.md), [How-To](docs/HOW-TO-GENERATE-ARCHITECTURE.md), [Patterns](docs/architecture-patterns.md)
- [docs/reference/](../../docs/reference/) — Constitution, governance, ADR template

---

## Structure

```
spec-driven/
├── automation-platform/     # Full example: Cursus Bridge, Silo, DORA
├── secure-document-api/     # Document API example
├── _shared/                 # Cross-cutting ADRs, examples
└── docs/                   # Guides and patterns
```
