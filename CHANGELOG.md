# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Automation (Market Best Practices)
- **OpenAPI validation** — `scripts/validate-openapi.sh` + `.redocly.yaml`; runs in CI
- **Markdown lint** — `scripts/lint-markdown.sh` + `.markdownlint.jsonc`; validates docs and ADRs
- **ArchUnit** — Architecture fitness tests in `practice-platform` and `spring-boot-demo` (no cycles, no generic exceptions)
- **Maven tests** — CI runs `mvn test` (includes ArchUnit) for Java services
- **Structurizr C4** — `workflows/spec-driven/02-design/c4/structurizr.dsl`; `scripts/generate-c4-diagrams.sh`; optional CI validation

### Ideas from Other GitHub Repos
- **AGENTS.md** — AI assistant guidance (inspired by GitHub Spec Kit); project overview, conventions, prompts
- **ADR enhancements** — Confirmation section (MADR), imperative verb naming (joelparkerhenderson), lifecycle stages
- **Fitness functions** — Concept in BEST-PRACTICES; automated checks that verify decisions
- **Clarify step** — Optional ASR refinement before Design (Spec Kit /speckit.clarify)
- **CITATION.cff** — Open-source citation metadata (common in academic/OSS projects)
- **References** — joelparkerhenderson/architecture-decision-record, MADR, milanm/architecture-docs in MARKET-BEST-PRACTICES

### Market Best Practices Alignment
- **Diátaxis documentation layout:** tutorials/, how-to/, reference/, explanation/
- **Constitution:** 15 principles (Hexagonal, zero-trust, C4, License to Build, docs-as-code, upkeep, ADR)
- **ADR enhancements:** Template with Status/Owner/Supersedes/Change History; adr-index.md; ADR-001/002 updated
- **HLD restructuring:** C4 model (Level 1 System Context, Level 2 Container, Level 3 Component)
- **Traceability:** ASR references in HLD; bidirectional flow matrix in GOVERNANCE-FLOW.md
- **CI:** `scripts/validate-docs.sh` validates doc structure and ADR index
- **Cross-references:** GOVERNANCE-FLOW, BEST-PRACTICES, MARKET-BEST-PRACTICES aligned to new paths

### Upkeep (Bidirectional Flow)
- **Code → Docs:** When development changes, update HLD/LLD/ADRs to keep architecture in sync
- Added "When You Change… Update This" matrix in GOVERNANCE-FLOW.md
- PR template with architecture upkeep checklist
- Cursor rules and BEST-PRACTICES updated with upkeep guidance

### LLD (Low-Level Design) Stage
- Added **03-lld/** — Low-Level Design between HLD and License
- Per-component design: class diagrams, port interfaces, data models
- Example: `lld-document-upload-service.md`, `lld-data-models.md`
- Renumbered: 03-license → 04-license, 04-build → 05-build
- Flow: RFP → Ingest → Design (HLD) → LLD → License → Build

### Governance Flow Alignment
- **Architecture Governance Factory** — Refocused on core vision: RFP → Architecture → Implementation
- Governance flow: Ingest (ASRs) → Design (HLD) → License (Compliance) → Build (Code)
- `docs/GOVERNANCE-FLOW.md` — Full flow description, how to run, how to add RFPs
- `workflows/spec-driven/` is the core; services/infra are reference outputs from example RFP

### Microservices + Independent devops-libs
- **services/** - Apps refactored as microservices (api-python, api-java, practice-platform, spring-boot-demo, angular-hybrid, containerized, observability-platform)
- **devops-libs** - Reusable libs moved to independent repo; consumed via git ref
- Infrastructure: Terraform modules from `${var.devops_libs_repo}//terraform-modules/*?ref=${var.devops_libs_ref}`
- CI: Reusable workflows from `susanavenda/devops-libs/.github/workflows/*@main`
- config/observability/: Local copy for Docker Compose (source: devops-libs)

### Added
- **Consolidated project structure** - All DevOps projects merged into one
  - `toolkit/` - Embedded devops-toolkit (workflows, Terraform modules, Ansible)
  - `apps/` - practice-platform, spring-boot-demo, containerized, angular-hybrid
  - `workflows/spec-driven/` - Spec-driven architecture factory
  - `content/blog/` - Blog metadata
  - `tools/video-to-frames/` - Video extraction utility
  - `apps/observability-platform/` - OpenTelemetry demo, Kafka APM Java

### Packages Refactor
- Replaced monolithic toolkit with **packages/** - reusable libs consumed by apps
- packages/: terraform-modules, github-workflows, docker-templates, kubernetes-templates, observability-config, ansible, scripts, project-templates, docs
- Apps reference packages via path or git ref; infra uses packages/terraform-modules

### Best Practices Revamp (2024)
- Two-tier CI: rapid (<10 min) + full pipeline per GCP K8s best practices
- Kubernetes: Pod Security (seccomp, no privilege escalation, capability drop), NetworkPolicy
- Observability: Python /metrics, Java /actuator/prometheus, Grafana auto-provisioning
- Docker Compose: Java service, full stack (Python + Java + Prometheus + Grafana)
- docs/BEST-PRACTICES.md: Well-Architected, State of DevOps 2024 alignment
- Dependabot for Maven, Docker, GitHub Actions, Terraform
- CodeQL analysis workflow
- Dependency review workflow
- Security audit workflow
- Release workflow
- PodDisruptionBudget for Kubernetes deployment
- Kubernetes Ingress template
- SECURITY.md
- Deployment and health-check scripts
