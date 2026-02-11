# Governance Flow: RFP → Architecture → Implementation

This project implements a **governance flow** that transforms business requirements (RFPs) into architecture and executable implementation.

## Flow Overview

```
    RFP                    Ingest              Design               LLD                 License                Build
(Requirements)     →    (ASRs)         →    (HLD, ADRs)     →    (Detail)    →    (Compliance)    →    (Code)
                             │                    │                    │                    │                    │
                             │                    │                    │                    │                    ├── Terraform
                             │                    │                    │                    │                    ├── OpenAPI
                             │                    │                    │                    │                    ├── Docker
                             │                    │                    │                    │                    ├── Kubernetes
                             │                    │                    │                    │                    └── Application code
```

## Stages

### 1. Ingest — Extract ASRs from RFP

**Input:** RFP document (business requirements, constraints, compliance needs)  
**Output:** Architecturally Significant Requirements (ASRs)

- Functional ASRs (service boundaries, capabilities)
- Non-functional ASRs (performance, scalability, security)
- Technical constraints
- Compliance requirements (NIS2, ISO27001, GDPR)
- Service decomposition proposal
- Risk assessment

**Optional: Clarify** — Before Design, refine underspecified ASRs. Ask questions, fill gaps, validate acceptance criteria. Reduces rework downstream (inspired by spec-driven clarify steps).

**Location:** `workflows/spec-driven/01-ingest/`  
**Example:** `rfp-secure-document-api.txt` → `asrs-extracted.md`

### 2. Design — Generate Architecture

**Input:** ASRs  
**Output:** High-Level Design (HLD), architecture diagrams, ADRs

- System architecture diagram (Mermaid)
- Component architecture (Hexagonal)
- Sequence diagrams for key flows
- Deployment architecture
- Security architecture (zero-trust, encryption)
- Technology stack
- API design
- Architecture Decision Records (ADRs)

**Location:** `workflows/spec-driven/02-design/`  
**Example:** `hld.md`, `adr-001-microservices-pattern.md`, `adr-002-hexagonal-architecture.md`

### 3. LLD — Low-Level Design

**Input:** HLD  
**Output:** Per-component design, data models, interface specs

- Class/module structure (Domain, Ports, Adapters)
- Port interface definitions
- Data model schemas (DB tables, OpenSearch mapping)
- API request/response shapes
- Component-level sequence diagrams
- Error handling and validation rules

**Location:** `workflows/spec-driven/03-lld/`  
**Example:** `lld-document-upload-service.md`, `lld-data-models.md`

### 4. License — Verify Compliance

**Input:** HLD + LLD  
**Output:** Compliance report, License to Build decision

- NIS2 Directive compliance
- ISO27001 compliance
- GDPR compliance
- Security review
- Gap analysis and remediation
- **Verdict:** LICENSE TO BUILD (with conditions) or BLOCKED

**Location:** `workflows/spec-driven/04-license/`  
**Example:** `compliance-verification.md`

### 5. Build — Generate Implementation

**Input:** Licensed HLD + LLD  
**Output:** Production-ready implementation

- **Terraform** — VPC, EKS, RDS, S3, Redis, OpenSearch
- **OpenAPI** — REST API specification
- **Docker** — Multi-stage Dockerfiles
- **Kubernetes** — Deployment, Service, HPA, PDB, NetworkPolicy
- **Application** — Domain entities, use cases, ports (Hexagonal pattern)

**Location:** `workflows/spec-driven/05-build/`  
**Reference implementations:** `services/`, `infrastructure/`

## How to Run the Flow

### With a New RFP

1. **Add your RFP** to `workflows/spec-driven/01-ingest/` (e.g. `rfp-my-project.txt`).
2. **Stage 1 (Ingest):** Use Cursor to extract ASRs. Prompt example:
   ```
   Analyze the RFP in 01-ingest/rfp-my-project.txt and extract Architecturally 
   Significant Requirements. Follow the format in 01-ingest/asrs-extracted.md.
   ```
3. **Stage 2 (Design):** Generate HLD and diagrams:
   ```
   Generate a High-Level Design based on the ASRs. Include Mermaid diagrams for 
   system architecture, component architecture, and sequence diagrams. 
   Follow Hexagonal Architecture patterns.
   ```
4. **Stage 3 (LLD):** Generate low-level design:
   ```
   Generate Low-Level Design for key components based on 02-design/hld.md. 
   Include class diagrams, port interfaces, data models (03-lld/lld-data-models.md), 
   and component-level sequence diagrams. See 03-lld/README.md for format.
   ```
5. **Stage 4 (License):** Verify compliance:
   ```
   Verify the HLD and LLD in 02-design/ and 03-lld/ against NIS2, ISO27001, and GDPR. 
   Generate a compliance verification report in 04-license/. Grant or deny License to Build.
   ```
6. **Stage 5 (Build):** Generate implementation:
   ```
   Generate implementation code based on the licensed HLD and LLD: Terraform, OpenAPI, 
   Docker, Kubernetes manifests, and example application code.
   ```

### With the Example RFP (Secure Document API)

All stages are already populated. Walk through the artifacts in order:

- `01-ingest/rfp-secure-document-api.txt`
- `01-ingest/asrs-extracted.md`
- `02-design/hld.md`
- `03-lld/lld-document-upload-service.md`, `03-lld/lld-data-models.md`
- `04-license/compliance-verification.md`
- `05-build/`

## Governance Principles

- **Requirements first** — No design without clear ASRs.
- **Compliance before build** — No implementation without License to Build.
- **Traceability** — RFP → ASRs → HLD → LLD → Code; decisions documented in ADRs.
- **Reusable patterns** — Hexagonal architecture, zero-trust, devops-libs for IaC.
- **Upkeep** — Code changes flow back into docs; architecture stays in sync.

---

## Upkeep: Keep Documentation in Sync

The flow is **bidirectional**. Changes in development must update the architecture documentation so that Idea ↔ Implementation remain traceable.

### When You Change… Update This

| Change type | Update these artifacts |
|-------------|------------------------|
| **New service / new API** | HLD (system diagram), LLD (component), ADR (if new pattern), OpenAPI |
| **API contract change** | OpenAPI, LLD data models, sequence diagrams if flows change |
| **New database table / schema** | LLD (lld-data-models.md), HLD if new data store |
| **Technology switch** (e.g. Redis → DynamoDB) | ADR (new decision), HLD, LLD adapters |
| **New compliance requirement** | ASRs (if from new RFP), 04-license (compliance verification) |
| **Refactor / rename** | LLD, HLD diagrams if component boundaries change |
| **New deployment target** | HLD (deployment diagram), Terraform/K8s, ADR if infra pattern changes |

### Upkeep Process

1. **On PR/merge:** Before merging a change, ask: *Does this require an update to HLD, LLD, or ADRs?*
2. **If yes:** Update the relevant docs in the same PR (or a follow-up PR). Prefer same PR for traceability.
3. **ADR for significant changes:** Add `adr-NNN-description.md` for technology choices, pattern changes, or major refactors.
4. **Review checklist:** Architecture reviewers verify docs reflect the implementation.

### AI Prompt for Upkeep

When you change code and need to update docs:

```
I changed [describe change]. Update the architecture documentation to reflect this:
- 02-design/hld.md — system/component diagrams
- 03-lld/ — data models, interfaces
- 05-build/api/openapi.yaml — if API changed
Create an ADR if this is a significant architectural decision.
```

### Automation Hints (optional)

- **CI:** Check that OpenAPI matches API implementation (e.g. contract tests).
- **PR template:** Checklist: "Does this change require HLD/LLD/ADR update? [ ]"
- **Pre-commit:** No automatic doc generation, but reminder in commit-msg hook.

---

## Related

- [workflows/spec-driven/README](../../workflows/spec-driven/README.md) — Detailed stage guide and prompts
- [HOW-TO-GENERATE-ARCHITECTURE](../../workflows/spec-driven/HOW-TO-GENERATE-ARCHITECTURE.md) — Practical AI generation tips
- [BEST-PRACTICES](BEST-PRACTICES.md) — CI/CD, K8s, security
- [MARKET-BEST-PRACTICES](../explanation/MARKET-BEST-PRACTICES.md) — Industry alignment (AWS, GitHub, C4, ADR, spec-driven)
