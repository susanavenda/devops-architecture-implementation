# Tutorial: Run Your First Governance Flow

Learn the Architecture Governance Factory by walking through the example RFP.

## Prerequisites

- Cursor (or AI-assisted editor)
- Git
- Docker (optional, for running reference services)

## Steps

### 1. Read the RFP

```bash
cat workflows/spec-driven/01-ingest/rfp-automation-platform.txt
```

This is the **input**—Comprehensive Technical Requirements: Cursus Bridge (Scheduler, Workflow Engine, Compliance Gate); Runners (Ansible, Puppet, Terraform, WSUS); 20K machines; full integration map (ServiceNow, CyberArk, Qualys, ELK, Dynatrace); DORA 2025.

### 2. Follow the Flow

Walk through each stage in order:

| # | Stage | Location | Artifact |
|---|-------|-----------|----------|
| 1 | Ingest | `01-ingest/` | ASRs extracted from RFP |
| 2 | Design | `02-design/` | HLD (C4 diagrams), ADRs |
| 3 | LLD | `03-lld/` | Per-component design, data models |
| 4 | License | `04-license/` | Compliance verification |
| 5 | Build | `05-build/` | Terraform, OpenAPI, Docker, K8s, code |

### 3. Understand C4 Levels

The HLD uses **C4 model** hierarchy:

- **Level 1 – System Context:** System and external actors
- **Level 2 – Container:** Deployable units (services, databases)
- **Level 3 – Component:** Internals of containers (Hexagonal structure)

### 4. Run Reference Services

```bash
docker compose up -d
# Document Ingest:  http://localhost:8000
# Document Metadata: http://localhost:8080
# Prometheus: http://localhost:9090
# Grafana: http://localhost:3000
```

### 5. Try Upkeep

Change something in `services/api-python/app.py` and update the relevant docs (HLD, LLD, OpenAPI) in the same PR. See [How to Upkeep Docs](../how-to/upkeep-docs.md).

## Next

- [How to Add an RFP](../how-to/add-rfp.md)
- [Governance Flow Reference](../reference/GOVERNANCE-FLOW.md)
