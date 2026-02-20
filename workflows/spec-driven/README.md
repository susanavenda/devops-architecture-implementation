# Spec-Driven Architecture Factory

> RFP → Ingest → Design (HLD) → LLD → License → Build

Governance flow that turns an RFP into architecture and implementation using AI-assisted generation.

---

## Projects

| Project | Description |
|---------|-------------|
| [automation-platform/](automation-platform/) | Automation Platform 2025 — Cursus Bridge; AAP on OpenShift; ~20K machines |
| [secure-document-api/](secure-document-api/) | Secure Document Management API (5-stage: Ingest → Design → LLD → License → Build) |
| [standalone-example/](standalone-example/) | **4-stage** complete example: Ingest → Design → License → Build (simpler reference) |

- **5-stage projects** (automation-platform, secure-document-api): `01-ingest` → `02-design` → `03-lld` → `04-license` → `05-build`
- **4-stage** (standalone-example): `01-ingest` → `02-design` → `03-license` → `04-build`

See each project README for details.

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
├── automation-platform/     # 5-stage: Cursus Bridge, Silo, DORA
├── secure-document-api/     # 5-stage: Document API example
├── standalone-example/      # 4-stage: Complete Ingest→Design→License→Build reference
├── _shared/                 # Cross-cutting ADRs, examples
└── docs/                   # Guides and patterns
```
