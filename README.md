# Architecture Governance Factory

> [DevOps Architecture Blog](https://sprinkle-stinger-24d.notion.site/DevOps-Architecture-Blog-82e724403aea47d481f3f88310c816e4)

A **governance flow** that turns an **RFP** into architecture and implementation: **RFP → Ingest → Design (HLD) → LLD → License → Build**. Includes **upkeep**: code changes flow back into docs. Aligned with [market best practices](docs/explanation/MARKET-BEST-PRACTICES.md).

```
┌─────────┐     ┌─────────┐     ┌─────────┐     ┌─────────┐     ┌─────────┐     ┌─────────────────────────────┐
│   RFP   │ ──► │ Ingest  │ ──► │ Design  │ ──► │   LLD   │ ──► │ License │ ──► │        Build                │
│(Input)  │     │ (ASRs)  │     │ (HLD,   │     │(Detail) │     │(Comply) │     │ Terraform, API, Docker,      │
│         │     │         │     │  ADRs)  │     │         │     │         │     │ Kubernetes, Application Code │
└─────────┘     └─────────┘     └─────────┘     └─────────┘     └─────────┘     └─────────────────────────────┘
                                                                                            │
                                                                                            ▼
                                                                                    ┌───────────────┐
                                                                                    │    Upkeep     │
                                                                                    │ Code → Docs   │
                                                                                    └───────────────┘
```

## Principles (Constitution)

- **Hexagonal** architecture, **zero-trust** security, **C4** diagrams
- **License to Build** before implementation
- **Docs-as-code**: HLD/LLD/ADRs in Git; **upkeep** in same PR
- **Traceability**: RFP → ASRs → HLD → LLD → Code

Full principles: [docs/reference/constitution.md](docs/reference/constitution.md)

## Documentation (Diátaxis)

| Type | Purpose |
|------|---------|
| [tutorials/](docs/tutorials/) | [Learn the Factory](docs/tutorials/learn-the-factory.md), getting started |
| [how-to/](docs/how-to/) | Add RFP, run stages, upkeep docs |
| [reference/](docs/reference/) | Governance flow, ADR index, constitution |
| [explanation/](docs/explanation/) | C4 model, traceability, market practices |

**Quick links:** [Governance Flow](docs/reference/GOVERNANCE-FLOW.md) · [ADR Index](docs/reference/adr-index.md) · [Repo Ecosystem](docs/reference/REPOS.md) · [How to Upkeep](docs/how-to/upkeep-docs.md) · [Architecture Overview](docs/explanation/architecture-overview.md) (Mermaid diagrams) · [AGENTS.md](AGENTS.md) (AI assistant guidance)

## Workflow Location

All stages in **`workflows/spec-driven/`**:

| Stage | Directory | Outputs |
|-------|-----------|---------|
| Ingest | `01-ingest/` | ASRs from RFP |
| Design | `02-design/` | HLD (C4), ADRs |
| LLD | `03-lld/` | Per-component design, data models |
| License | `04-license/` | Compliance verification |
| Build | `05-build/` | Terraform, OpenAPI, Docker, K8s, code |

## Quick Start

```bash
# 1. Read the RFP
cat workflows/spec-driven/01-ingest/rfp-secure-document-api.txt

# 2. Follow the flow (see docs/tutorials/getting-started.md)

# 3. Run reference services
docker compose up -d
# http://localhost:8000  http://localhost:8080  http://localhost:9090
```

## Consuming devops-libs

- **Terraform:** `source = "git::https://github.com/susanavenda/devops-libs//terraform-modules/vpc?ref=main"`
- **CI:** `uses: susanavenda/devops-libs/.github/workflows/infrastructure-security.yml@main`

See [devops-libs](../devops-libs/README.md).

## License

MIT
