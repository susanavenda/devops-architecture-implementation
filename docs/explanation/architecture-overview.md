# Architecture Governance Factory — Overview

Mermaid diagrams explaining the project.

---

## 1. Governance Flow (Forward)

The main pipeline: from business requirements to executable code.

```mermaid
flowchart LR
    subgraph Input
        RFP[RFP<br/>Requirements]
    end

    subgraph Pipeline
        I[1. Ingest<br/>ASRs]
        D[2. Design<br/>HLD, ADRs]
        L[3. LLD<br/>Detail]
        X[4. License<br/>Compliance]
        B[5. Build<br/>Code]
    end

    subgraph Outputs
        Terraform[Terraform]
        OpenAPI[OpenAPI]
        Docker[Docker]
        K8s[Kubernetes]
        App[Application]
    end

    RFP --> I
    I --> D
    D --> L
    L --> X
    X --> B
    B --> Terraform
    B --> OpenAPI
    B --> Docker
    B --> K8s
    B --> App
```

---

## 2. Bidirectional Flow (Upkeep)

Code changes must update documentation. Same PR for both.

```mermaid
flowchart TB
    subgraph Forward["RFP → Code"]
        RFP[RFP] --> ASR[ASRs]
        ASR --> HLD[HLD + ADRs]
        HLD --> LLD[LLD]
        LLD --> Lic[License]
        Lic --> Code[Code]
    end

    subgraph Backward["Code → Docs (Upkeep)"]
        Code2[Code Changes] --> |"New service/API"| HLD2[Update HLD, LLD, ADR]
        Code2 --> |"API contract change"| OpenAPI2[Update OpenAPI]
        Code2 --> |"Schema change"| LLD2[Update LLD]
        Code2 --> |"Tech switch"| ADR2[New ADR]
    end

    Code -.->|"Same PR"| Code2
```

---

## 3. Traceability Chain

Every artifact links to the next. Full trace: RFP → Code.

```mermaid
flowchart LR
    RFP[RFP<br/>rfp-*.txt] --> ASR[ASRs<br/>asrs-*.md]
    ASR --> HLD[HLD<br/>hld.md]
    HLD --> ADR[ADRs<br/>adr-*.md]
    HLD --> LLD[LLD<br/>lld-*.md]
    LLD --> API[OpenAPI<br/>openapi.yaml]
    LLD --> Code[Code<br/>services/, 05-build/]

    style RFP fill:#e8f4f8
    style Code fill:#e8f5e9
```

---

## 4. Documentation Structure (Diátaxis)

Four types of docs, each with a different purpose.

```mermaid
flowchart TB
    subgraph Diátaxis["docs/"]
        T[tutorials/<br/>Learning, step-by-step]
        H[how-to/<br/>Tasks, problem-solving]
        R[reference/<br/>Technical specs]
        E[explanation/<br/>Concepts, context]
    end

    User[User Need] --> T
    User --> H
    User --> R
    User --> E

    T -.-> |"getting-started"| T1[First flow]
    H -.-> |"add-rfp, upkeep-docs"| H1[Operational]
    R -.-> |"GOVERNANCE-FLOW, constitution, adr-index"| R1[Lookup]
    E -.-> |"C4, traceability, market practices"| E1[Understand]
```

---

## 5. CI / Automation Pipeline

What runs on push/PR to keep things valid.

```mermaid
flowchart TB
    subgraph Validate["Validation Jobs"]
        V1[validate-docs.sh]
        V2[validate-openapi.sh]
        V3[lint-markdown.sh]
        V4[Structurizr DSL]
    end

    subgraph Build["Build Jobs"]
        B1[Terraform validate]
        B2[Docker build]
        B3[Maven test]
    end

    PR[Pull Request] --> Validate
    PR --> Build

    Validate --> V1
    Validate --> V2
    Validate --> V3
    Validate --> V4

    Build --> B1
    Build --> B2
    Build --> B3

    B3 -.-> |"ArchUnit"| Arch[Architecture fitness]
```

---

## 6. Principles (Constitution)

The 15 principles that guide every decision.

```mermaid
mindmap
  root((Architecture<br/>Governance<br/>Factory))
    Architecture
      Hexagonal
      Zero-trust
      C4 diagrams
    Flow
      License to Build
      RFP → Code
      Upkeep
    Docs
      Docs-as-code
      Diátaxis
      Traceability
    Decisions
      ADR
      Supersede not delete
    Automation
      Fitness functions
      CI gates
```

---

## 7. Workflow Directory Map

Where everything lives in the repo.

```mermaid
flowchart LR
    subgraph workflows["workflows/spec-driven/"]
        D1[01-ingest/<br/>RFP, ASRs]
        D2[02-design/<br/>HLD, ADRs, C4]
        D3[03-lld/<br/>Per-component]
        D4[04-license/<br/>Compliance]
        D5[05-build/<br/>Terraform, API, Docker, K8s]
    end

    subgraph Supporting["Supporting"]
        docs[docs/<br/>tutorials, how-to, reference, explanation]
        services[services/<br/>practice-platform, api-*]
        infra[infrastructure/<br/>Terraform]
        scripts[scripts/<br/>validate-*, lint-*]
    end

    D1 --> D2 --> D3 --> D4 --> D5
    docs --> D1
    D5 --> services
    D5 --> infra
    scripts --> D2
    scripts --> D5
```

---

## Related

- [Governance Flow](../reference/GOVERNANCE-FLOW.md)
- [Constitution](../reference/constitution.md)
- [C4 Model](c4-model.md)
- [Traceability](traceability.md)
