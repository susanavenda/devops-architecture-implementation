# Architecture Governance Flow

> **This is the core of the project.** RFP → Ingest → Design (HLD) → LLD → License → Build.

This directory implements the governance flow that turns an RFP into architecture and implementation. The example below uses the **Secure Document Management API** RFP.

---

## 🎯 Overview

This example shows how to transform a business requirement (RFP) into a fully architected, compliance-verified, and implementation-ready system using AI-assisted architecture generation.

**Project:** Secure Document Management API  
**Architecture Pattern:** Microservices with Hexagonal Architecture  
**Security Model:** Zero-trust with mTLS  
**Compliance:** NIS2, ISO27001, GDPR

---

## 📋 Workflow Stages

### Stage 1: Ingest 📥
**Goal:** Extract Architecturally Significant Requirements (ASRs) from RFP

**Files:**
- `01-ingest/rfp-secure-document-api.txt` - Original RFP
- `01-ingest/asrs-extracted.md` - Extracted ASRs

**What AI Generated:**
- Functional ASRs (F-ASR-001 to F-ASR-004)
- Non-functional ASRs (NF-ASR-001 to NF-ASR-005)
- Technical constraints
- Compliance requirements
- Service decomposition proposal
- Risk assessment

**Key Outputs:**
- ✅ Service boundaries identified
- ✅ Performance requirements quantified
- ✅ Security requirements extracted
- ✅ Compliance requirements mapped

---

### Stage 2: Design 🎨
**Goal:** Generate High-Level Design (HLD) with architecture diagrams

**Files:**
- `02-design/hld.md` - Complete HLD document
- `02-design/adr-001-microservices-pattern.md` - Architecture Decision Record
- `02-design/adr-002-hexagonal-architecture.md` - Architecture Decision Record

**What AI Generated:**
- ✅ System architecture diagram (Mermaid)
- ✅ Component architecture (Hexagonal)
- ✅ Sequence diagrams (upload, search, auth flows)
- ✅ Deployment architecture
- ✅ Security architecture (zero-trust, encryption)
- ✅ Technology stack selection
- ✅ Scalability design
- ✅ Observability strategy
- ✅ API design
- ✅ Architecture Decision Records (ADRs)

**Key Diagrams:**
- System architecture (microservices, data layer, infrastructure)
- Hexagonal architecture per service
- Sequence diagrams for key flows
- Deployment architecture (AWS, Kubernetes)
- Security architecture (zero-trust zones, encryption)

---

### Stage 3: LLD (Low-Level Design) 📐
**Goal:** Per-component detailed design—classes, data models, interfaces

**Files:**
- `03-lld/lld-document-upload-service.md` - Document Upload Service (class diagram, ports, flows)
- `03-lld/lld-data-models.md` - DB schemas, OpenSearch mapping, API shapes

**What LLD Provides:**
- ✅ Class/module structure (Hexagonal: Domain, Ports, Adapters)
- ✅ Port interface definitions (TypeScript/Java)
- ✅ Data model (PostgreSQL, OpenSearch)
- ✅ Component-level sequence diagrams
- ✅ Error handling and validation rules

---

### Stage 4: License ✅
**Goal:** Verify compliance and grant "License to Build"

**Files:**
- `04-license/compliance-verification.md` - Complete compliance report

**What AI Generated:**
- ✅ NIS2 Directive compliance check
- ✅ ISO27001 compliance verification
- ✅ GDPR compliance assessment
- ✅ Security architecture review
- ✅ Risk assessment
- ✅ Compliance gap analysis
- ✅ Remediation plan
- ✅ **LICENSE TO BUILD** decision

**Compliance Status:**
- ✅ NIS2: **COMPLIANT** (with process requirements)
- ✅ ISO27001: **COMPLIANT** (with process requirement)
- ⚠️ GDPR: **PARTIALLY COMPLIANT** (requires feature implementation)

**Verdict:** ✅ **LICENSE TO BUILD GRANTED** (with conditions)

---

### Stage 5: Build 🔨
**Goal:** Generate implementation code

**Files:**
- `05-build/terraform/` - Infrastructure as Code (Terraform)
- `05-build/api/openapi.yaml` - OpenAPI 3.0 specification
- `05-build/docker/` - Dockerfile for services
- `05-build/kubernetes/` - Kubernetes manifests
- `05-build/application/` - Example application code (TypeScript/Node.js)

**What AI Generated:**
- ✅ **Terraform:** Complete AWS infrastructure (VPC, EKS, RDS, Redis, OpenSearch, S3, KMS)
- ✅ **OpenAPI:** Complete REST API specification
- ✅ **Docker:** Production-ready Dockerfile with security best practices
- ✅ **Kubernetes:** Deployment, Service, HPA, PDB, NetworkPolicy
- ✅ **Istio:** Service mesh configuration (mTLS, routing)
- ✅ **Application Code:** Domain entities, use cases, ports (Hexagonal Architecture)

**Implementation Highlights:**
- Infrastructure as Code (Terraform)
- Container orchestration (Kubernetes)
- Service mesh (Istio) for mTLS
- Zero-trust network policies
- Auto-scaling (HPA)
- Health checks and probes
- Security best practices (non-root, read-only filesystem)

---

## 🚀 How to Use This Example

### For Learning
1. **Read sequentially:** Start with Stage 1, progress through each stage
2. **Study the artifacts:** Understand what each stage produces
3. **Examine the diagrams:** See how architecture evolves
4. **Review the code:** Understand implementation patterns

### For Your Own Projects
1. **Copy the structure:** Use this as a template
2. **Replace the RFP:** Start with your own requirements
3. **Follow the workflow:** Use Cursor AI to generate each stage
4. **Customize:** Adapt to your technology stack and constraints

### For AI Generation
Use these prompts with Cursor:

**Stage 1 (Ingest):**
```
Analyze the RFP in 01-ingest/rfp-secure-document-api.txt and extract 
Architecturally Significant Requirements (ASRs). Follow the format 
in 01-ingest/asrs-extracted.md.
```

**Stage 2 (Design):**
```
Generate a High-Level Design document based on the ASRs in 
01-ingest/asrs-extracted.md. Include Mermaid diagrams for system 
architecture, component architecture, and sequence diagrams. Follow 
Hexagonal Architecture patterns.
```

**Stage 3 (LLD):**
```
Generate Low-Level Design for the Document Upload Service based on 
02-design/hld.md. Use 03-lld/lld-document-upload-service.md as format. 
Include class diagram, port interfaces, data model, sequence diagram.
```

**Stage 4 (License):**
```
Verify the HLD in 02-design/hld.md and LLD in 03-lld/ against NIS2, 
ISO27001, and GDPR. Generate a compliance verification report in 
04-license/compliance-verification.md.
```

**Stage 5 (Build):**
```
Generate implementation code for the Secure Document Management API 
based on the HLD in 02-design/hld.md and LLD in 03-lld/:
1. Terraform for AWS infrastructure
2. OpenAPI specification
3. Dockerfile for Node.js service
4. Kubernetes manifests with Istio
5. Example application code (TypeScript, Hexagonal Architecture)
```

---

## 📊 Workflow Summary

```
┌─────────────────────────────────────────────────────────────┐
│                    STAGE 1: INGEST                          │
│  Input: RFP (Business Requirements)                         │
│  Output: ASRs (Architecturally Significant Requirements)    │
│  AI Task: Extract requirements, identify constraints        │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                    STAGE 2: DESIGN                          │
│  Input: ASRs                                                │
│  Output: HLD + Diagrams + ADRs                              │
│  AI Task: Generate architecture, diagrams, decisions         │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                    STAGE 3: LLD                             │
│  Input: HLD                                                 │
│  Output: Per-component design, data models, interfaces      │
│  AI Task: Generate class diagrams, ports, schemas           │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                    STAGE 4: LICENSE                         │
│  Input: HLD + LLD                                           │
│  Output: Compliance Report + License Decision               │
│  AI Task: Verify compliance, identify gaps                  │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                    STAGE 5: BUILD                           │
│  Input: HLD + LLD (with License)                            │
│  Output: Terraform + API + Docker + K8s + Code              │
│  AI Task: Generate implementation code                      │
└─────────────────────────────────────────────────────────────┘
```

---

## 🎓 Key Learnings

### What AI Can Generate
- ✅ **Architecture diagrams** (Mermaid)
- ✅ **Design documents** (HLD, ADRs)
- ✅ **Infrastructure code** (Terraform)
- ✅ **API specifications** (OpenAPI)
- ✅ **Container definitions** (Dockerfile)
- ✅ **Orchestration configs** (Kubernetes)
- ✅ **Application code** (Domain, Use Cases, Ports)

### What Requires Human Input
- ⚠️ **Business requirements** (RFP)
- ⚠️ **Compliance decisions** (approval)
- ⚠️ **Technology choices** (when multiple options exist)
- ⚠️ **Risk tolerance** (business decision)
- ⚠️ **Implementation review** (code quality, testing)

### Best Practices Demonstrated
- ✅ **Hexagonal Architecture** for testability
- ✅ **Zero-trust security** model
- ✅ **Infrastructure as Code** (Terraform)
- ✅ **Compliance-first** approach
- ✅ **Observability** built-in
- ✅ **Security best practices** (encryption, mTLS, non-root)

---

## 📁 Directory Structure

```
workflow-examples/
├── README.md                          # This file
├── 01-ingest/
│   ├── rfp-secure-document-api.txt    # Original RFP
│   └── asrs-extracted.md              # Extracted ASRs
├── 02-design/
│   ├── hld.md                         # High-Level Design
│   ├── adr-001-microservices-pattern.md
│   └── adr-002-hexagonal-architecture.md
├── 03-lld/
│   ├── lld-document-upload-service.md # Per-component LLD
│   └── lld-data-models.md             # Data schemas
├── 04-license/
│   └── compliance-verification.md     # Compliance report
└── 05-build/
    ├── terraform/                     # Infrastructure as Code
    ├── api/                           # API specifications
    ├── docker/                        # Container definitions
    ├── kubernetes/                    # K8s manifests
    ├── application/                   # Application code
    └── README.md                      # Build phase guide
```

---

## 🔗 Related Documentation

- **Governance Flow:** [docs/reference/GOVERNANCE-FLOW.md](../../docs/reference/GOVERNANCE-FLOW.md)
- **AI Architecture Generation:** [AI-ARCHITECTURE-GENERATION.md](AI-ARCHITECTURE-GENERATION.md)
- **How to Generate:** [HOW-TO-GENERATE-ARCHITECTURE.md](HOW-TO-GENERATE-ARCHITECTURE.md)
- **Constitution & Best Practices:** [docs/reference/](../../docs/reference/)
- **Example Architecture:** [05-build/examples/example-generated-architecture.md](05-build/examples/example-generated-architecture.md)

---

## 🔄 Upkeep: Code Changes → Docs

When you change implementation (services, API, infrastructure), update the architecture docs in the same PR:

| Change | Update |
|--------|--------|
| New service / API | HLD (system diagram), LLD, OpenAPI, ADR |
| API contract change | OpenAPI, LLD data models |
| Schema / infra change | LLD, HLD deployment diagram |
| Tech switch / refactor | ADR, HLD, LLD |

See [docs/reference/GOVERNANCE-FLOW.md § Upkeep](../../docs/reference/GOVERNANCE-FLOW.md#upkeep-keep-documentation-in-sync).

---

## 💡 Next Steps

1. **Try it yourself:** Use Cursor AI to generate architecture for your project
2. **Customize:** Adapt this workflow to your organization's needs
3. **Extend:** Add more stages (e.g., Testing, Deployment, Operations)
4. **Automate:** Create scripts to automate workflow transitions
5. **Upkeep:** Keep HLD/LLD/ADRs in sync when code changes
6. **Share:** Contribute improvements back to the factory

---

## ✅ Verification Checklist

- [x] Stage 1: ASRs extracted from RFP
- [x] Stage 2: HLD with diagrams generated
- [x] Stage 3: LLD with data models and interfaces
- [x] Stage 4: Compliance verified, License granted
- [x] Stage 5: Implementation code generated
- [x] All artifacts follow Hexagonal Architecture
- [x] Security and compliance requirements met
- [x] Infrastructure as Code implemented
- [x] Observability and monitoring included

---

*This complete workflow example demonstrates the power of AI-assisted architecture generation in the Spec-Driven Architecture Factory.*
