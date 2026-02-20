# Architecture Patterns — Cursor Rules

Reference for software and infrastructure architecture patterns. Use when generating or reviewing architecture and code.

---

## Table of Contents

**Quick reference**
- [When Generating Code](#when-generating-code) — Checklist and pattern index

**I. Core application architecture**
- [Hexagonal Architecture (Ports & Adapters)](#hexagonal-architecture-ports--adapters)
- [Microservices Architecture](#microservices-architecture)
- [Zero-Trust Security Architecture](#zero-trust-security-architecture)
- [Compliance Patterns](#compliance-patterns)

**II. Distributed systems & integration**
- [Event-Driven Architecture](#event-driven-architecture)
- [CQRS](#cqrs-command-query-responsibility-segregation)
- [API Gateway Pattern](#api-gateway-pattern)
- [Saga Pattern](#saga-pattern-distributed-transactions)
- [Circuit Breaker & Resilience](#circuit-breaker--resilience)
- [Repository Pattern](#repository-pattern)
- [Strangler Fig & Anti-Corruption Layer](#strangler-fig--anti-corruption-layer-acl)
- [Backend for Frontend (BFF)](#backend-for-frontend-bff)
- [Idempotency Pattern](#idempotency-pattern)
- [Outbox Pattern](#outbox-pattern-reliable-event-publishing)
- [Domain-Driven Design (DDD)](#domain-driven-design-ddd-concepts)
- [Sidecar & Service Mesh](#sidecar--service-mesh)

**III. Infrastructure**
- [Infrastructure Patterns](#infrastructure-patterns) (IaC, GitOps, CI/CD, containers, observability, DR)

**IV. Software architecture styles**
- [Software Architecture Patterns](#software-architecture-patterns) (Layered, MVC, Clean, Onion, Serverless, Monolith, Event Sourcing)

**V. Alignment**
- [Alignment: Infrastructure & Software Architecture](#alignment-infrastructure--software-architecture)

**VI. Modern patterns (2024–2025)**
- [Modern Architecture Patterns](#modern-architecture-patterns-2024-2025) (Dapr, Platform Eng, FinOps, etc.)

**VII. Data, API, caching**
- [Database Patterns](#database-patterns)
- [Caching Patterns](#caching-patterns)
- [API Patterns](#api-patterns)
- [Data Patterns](#data-patterns)

**VIII. Deployment, testing, security, performance**
- [Testing Patterns](#testing-patterns)
- [Deployment Patterns](#deployment-patterns)
- [Security Patterns](#security-patterns)
- [Performance Patterns](#performance-patterns)

**IX. Reliability**
- [High Availability (HA) Patterns](#high-availability-ha-patterns)
- [Disaster Recovery (DR) Patterns](#disaster-recovery-dr-patterns)

**X. Networking**
- [Cloud Network Patterns](#cloud-network-patterns)
- [On-Premises Network Patterns](#on-premises-network-patterns)

**Reference**
- [Reference Examples](#reference-examples)

---

# Part I — Core Application Architecture

## Hexagonal Architecture (Ports & Adapters)

```mermaid
graph TB
    subgraph Inbound["Inbound Adapters"]
        REST[REST API]
        Events[Event Listener]
    end
    subgraph Ports["Ports (Interfaces)"]
        InPort[Inbound Port]
        OutPort[Outbound Port]
    end
    subgraph Core["Application Core"]
        Domain[Domain Logic]
        UseCase[Use Cases]
    end
    subgraph Outbound["Outbound Adapters"]
        DB[(Database)]
        S3[S3 Storage]
        Ext[External API]
    end
    REST --> InPort
    Events --> InPort
    InPort --> UseCase
    UseCase --> Domain
    Domain --> OutPort
    OutPort --> DB
    OutPort --> S3
    OutPort --> Ext
    style Domain fill:#e8f5e9
    style Core fill:#e3f2fd
```

### Core Principles

1. **Domain Layer Independence**: Domain has NO external dependencies
   - No imports from infrastructure
   - Pure business logic
   - Testable without mocks

2. **Ports Define Interfaces**: Application layer defines ports (interfaces)
   - Inbound ports: What the application needs (e.g., `UploadPort`)
   - Outbound ports: What the application provides (e.g., `StoragePort`)

3. **Adapters Implement Ports**: Infrastructure adapters implement ports
   - REST adapter implements inbound ports
   - S3 adapter implements outbound ports
   - Can swap adapters without changing domain

### Structure

```
Service/
├── domain/                    # NO external dependencies
│   ├── entities/
│   │   └── Document.ts         # Domain entity
│   ├── value-objects/
│   │   └── DocumentId.ts       # Value object
│   └── domain-services/
│       └── DocumentValidator.ts # Domain service
│
├── application/                # Depends on domain only
│   ├── ports/
│   │   ├── UploadPort.ts       # Interface (inbound)
│   │   └── StoragePort.ts      # Interface (outbound)
│   └── use-cases/
│       └── UploadDocumentUseCase.ts  # Implements UploadPort
│
└── adapters/                  # Implements ports
    ├── inbound/
    │   ├── rest/
    │   │   └── DocumentController.ts  # Implements UploadPort
    │   └── events/
    │       └── DocumentEventListener.ts
    └── outbound/
        ├── s3/
        │   └── S3StorageAdapter.ts     # Implements StoragePort
        └── database/
            └── PostgresAdapter.ts      # Implements StoragePort
```

## Microservices Architecture

```mermaid
graph LR
    subgraph Clients
        Web[Web]
        Mobile[Mobile]
    end
    GW[API Gateway]
    subgraph Services
        S1[Order Service]
        S2[User Service]
        S3[Inventory Service]
    end
    subgraph Data
        DB1[(DB1)]
        DB2[(DB2)]
        MQ[Message Queue]
    end
    Web --> GW
    Mobile --> GW
    GW --> S1
    GW --> S2
    GW --> S3
    S1 --> DB1
    S2 --> DB2
    S1 --> MQ
    S3 --> MQ
```

### Service Boundaries

**Identify services by:**
- Business capability (e.g., Document Management)
- Data ownership (e.g., Document metadata)
- Independent scalability needs
- Technology diversity requirements

### Inter-Service Communication

**Synchronous:**
- REST APIs for request/response
- gRPC for high-performance needs
- mTLS for security

**Asynchronous:**
- Message queues (SQS/SNS, Kafka) for events
- Event-driven architecture for eventual consistency

## Zero-Trust Security Architecture

```mermaid
graph TB
    Internet[Internet Zone<br/>Public]
    DMZ[DMZ Zone<br/>API Gateway + WAF]
    App[Application Zone<br/>Microservices]
    Data[Data Zone<br/>Databases]
    Internet -->|TLS 1.3| DMZ
    DMZ -->|mTLS| App
    App -->|mTLS| Data
    style Internet fill:#ffebee
    style DMZ fill:#fff3e0
    style App fill:#e8f5e9
    style Data fill:#e3f2fd
```

### Network Segmentation

### Security Controls

1. **Network Policies**: Kubernetes NetworkPolicy restricts pod-to-pod communication
2. **Service Mesh**: Istio enforces mTLS between services
3. **Security Groups**: AWS Security Groups with least privilege
4. **WAF**: Web Application Firewall at API Gateway
5. **RBAC**: Role-based access control at application level

### Encryption

**In Transit:**
- TLS 1.3 for client-to-gateway
- mTLS (Istio) for inter-service

**At Rest:**
- AES-256 encryption for S3
- Database encryption (RDS)
- KMS key management

## Compliance Patterns

```mermaid
graph LR
    subgraph Compliance["Compliance Framework"]
        NIS2[NIS2<br/>Risk Mgmt, Incident, BC]
        ISO[ISO27001<br/>Access, Crypto, Ops]
        GDPR[GDPR<br/>Data Rights, Privacy]
    end
    Arch[Architecture] --> NIS2
    Arch --> ISO
    Arch --> GDPR
    NIS2 --> Verify[Verify & Sign-off]
    ISO --> Verify
    GDPR --> Verify
```

### NIS2 Compliance
- Risk management procedures
- Security monitoring and detection
- Incident handling
- Business continuity

### ISO27001 Compliance
- Access control (A.9)
- Cryptography (A.10)
- Operations security (A.12)
- Communications security (A.13)

### GDPR Compliance
- Data protection principles
- Data subject rights (access, rectification, erasure, portability)
- Data protection by design and by default

---

# Quick Reference — When Generating Code

## When Generating Code

```mermaid
flowchart LR
    subgraph Include["Always Include"]
        S[Security]
        O[Observability]
        R[Resilience]
        C[Compliance]
        D[Documentation]
    end
    subgraph Patterns["Follow"]
        SW[Software]
        INF[Infrastructure]
        SEC[Security]
    end
    Include --> Patterns
```

### Always Include:

1. **Security**: Encryption, mTLS, non-root containers, network policies
2. **Observability**: Health checks, metrics, logs, tracing
3. **Resilience**: Retries, circuit breakers, timeouts
4. **Compliance**: Audit logs, access control, encryption
5. **Documentation**: Comments, README files, ADRs

### Follow Patterns:

**Software Architecture:**
- **Hexagonal Architecture** for application code
- **Microservices** for service boundaries
- **Dapr (Distributed Application Runtime)** for language-agnostic distributed apps
- **Event-Driven** for async processing
- **CQRS** for read/write separation
- **API Gateway** for single entry point, auth, rate limiting
- **Repository** for persistence abstraction
- **Circuit Breaker / Resilience** for external calls
- **Idempotency** for payments, orders, uploads; **Outbox** for reliable events
- **Saga** (choreography or orchestration) for cross-service workflows
- **BFF** when multiple client types need different APIs
- **Strangler Fig / ACL** when migrating or integrating legacy
- **DDD** (bounded contexts, aggregates, ubiquitous language) for complex domains
- **Clean/Onion Architecture** for framework independence
- **Event Sourcing** for audit and time travel
- **Observability-Driven Development** (OpenTelemetry, correlation IDs, SLI/SLO)

**API Patterns:**
- **REST** for CRUD operations and public APIs
- **GraphQL** for flexible queries and mobile apps
- **gRPC** for high-performance microservices communication
- **tRPC** for type-safe TypeScript APIs

**Database Patterns:**
- **Sharding** for horizontal scalability
- **Replication** (master-slave, multi-master) for high availability
- **Partitioning** (horizontal/vertical) for query optimization
- **CDC (Change Data Capture)** for real-time data synchronization

**Caching Patterns:**
- **Cache-Aside** for read-heavy workloads
- **Write-Through** for strong consistency
- **Write-Behind** for maximum write performance

**Deployment Patterns:**
- **Blue-Green** for instant rollback and zero downtime
- **Canary** for gradual rollout and risk mitigation
- **Rolling** for Kubernetes default deployments
- **Feature Flags** for decoupling deployment from release

**Infrastructure:**
- **Infrastructure as Code (IaC)** with Terraform for all cloud resources
- **Infrastructure Orchestration** (beyond automation: workflows, approvals, drift remediation)
- **GitOps** (ArgoCD/Flux) for Kubernetes deployments
- **CI/CD Pipelines** with automated testing, security scanning, and deployment
- **Containerization** with multi-stage builds, non-root users, health checks
- **Kubernetes Orchestration** (Deployments, Services, HPA, NetworkPolicies)
- **Service Mesh** (Istio/Linkerd) for mTLS, retries, and observability
- **Observability** (Metrics/Prometheus, Logs/ELK, Tracing/Jaeger, OpenTelemetry)
- **Disaster Recovery** (backups, multi-AZ, multi-region, DR testing)

**High Availability (HA):**
- **Active-Active** for stateless, 99.99%+ uptime, global load balancer
- **Active-Passive** for cost-effective HA with 1–2 min failover
- **Multi-AZ** for single-region resilience; **session/state** in external store (Redis/DB)

**Disaster Recovery (DR):**
- **Backup and Restore** for lowest cost; RTO hours
- **Pilot Light** for minimal DR footprint; scale-up on failover
- **Warm Standby** for scaled-down full stack in DR region
- **Multi-Site Active-Active** for near-zero RTO/RPO; define RTO/RPO and test runbooks

**Cloud Network Patterns:**
- **VPC/VNet** with public/private subnets and security groups/NSGs
- **VPC Peering** for direct VPC-to-VPC (no transitive routing)
- **Hub-and-Spoke** (Transit Gateway / Virtual WAN) for many VPCs and central security
- **PrivateLink / Private Endpoints** for private access to cloud services
- **Hybrid**: VPN (cost-effective) or **ExpressRoute/Direct Connect** (high bandwidth) + **SD-WAN** for branches

**On-Premises Network Patterns:**
- **DMZ (perimeter)** for public-facing services; firewall between internet and LAN
- **Network Segmentation** (VLANs/subnets) by function; limit blast radius
- **Zero-Trust / Microsegmentation** (identity + least privilege + assume breach)
- **Hybrid connectivity** (VPN, ExpressRoute/Direct Connect, SD-WAN) to cloud hub
- **On-prem HA**: redundant links, active-passive/active-active edge devices

**Multi-Cloud Architecture** for vendor independence and resilience
- **Platform Engineering** (IDP) for developer self-service and golden paths
- **FinOps as Code** for automated cost optimization and governance
- **WebAssembly (WASM)** for edge computing and lightweight workloads
- **Shift-Left Security** (SAST, DAST, dependency scanning, SBOM in CI/CD)
- **AI/ML Integration** (MLOps, feature stores, model serving, monitoring)

**Security:**
- **Zero-Trust** network architecture
- **Encryption** at rest (AES-256, KMS) and in transit (TLS 1.3, mTLS)
- **Network Policies** and Security Groups with least privilege
- **RBAC** at application and infrastructure levels
- **OAuth 2.0 / OIDC** for authentication and authorization
- **mTLS** for service-to-service communication
- **Shift-Left Security** (SAST, DAST, dependency scanning, SBOM)

**Testing Patterns:**
- **Contract Testing** (Pact) for microservices integration testing
- **Chaos Engineering** (Chaos Mesh, Litmus) for resilience validation
- **Contract-Driven Development** for API design

**Performance Patterns:**
- **CDN** for global content delivery and edge computing
- **Lazy Loading** for on-demand resource loading
- **Caching** (Cache-Aside, Write-Through, Write-Behind) for performance optimization

**Alignment:**
- ✅ Service boundaries = Infrastructure modules = CI/CD pipelines
- ✅ Ports/Adapters = Service mesh routes = Network policies
- ✅ Domain events = Message broker topics = Event handlers
- ✅ Observability covers all layers (app, infrastructure, network)

---

# Part II — Distributed Systems & Integration

## Event-Driven Architecture

```mermaid
graph LR
    subgraph Producers
        P1[Service A]
        P2[Service B]
    end
    subgraph Broker["Message Broker"]
        Kafka[Kafka / SQS]
        DLQ[Dead Letter Queue]
    end
    subgraph Consumers
        C1[Service C]
        C2[Service D]
        C3[Service E]
    end
    P1 --> Kafka
    P2 --> Kafka
    Kafka --> C1
    Kafka --> C2
    Kafka --> C3
    Kafka -.failed.-> DLQ
```

### Principles

1. **Events as First-Class Citizens**: Services publish domain events; others subscribe
2. **Loose Coupling**: Producers don't know consumers; use message broker (Kafka, SQS/SNS)
3. **Event Sourcing** (optional): Store state changes as event log; rebuild state by replaying

### When to Use

- Async workflows (e.g., document uploaded → virus scan → index → notify)
- Decoupling services that don't need synchronous response
- Audit trails and compliance (immutable event log)
- Fan-out (one event, many consumers)

### Patterns

- **Event notification**: Small payload, consumer fetches details if needed
- **Event-carried state transfer**: Event contains data needed by consumers
- **Outbox pattern**: Write event to DB outbox in same transaction as domain change; separate process publishes to broker (ensures at-least-once, no dual-write)

### Structure

```
Producer Service → Message Broker (Kafka/SQS) → Consumer Service(s)
                  ↓
            Dead Letter Queue (failed messages)
```

---

## CQRS (Command Query Responsibility Segregation)

```mermaid
graph TB
    subgraph Write["Write Side"]
        Cmd[Command]
        Handler[Command Handler]
        Domain[Domain]
        Repo[Repository]
        Primary[(Primary DB)]
        Handler --> Domain
        Domain --> Repo
        Repo --> Primary
        Domain -->|Event| Broker
    end
    subgraph Broker["Event Bus"]
        MQ[Message Queue]
    end
    subgraph Read["Read Side"]
        Sub[Event Handler]
        ReadModel[Read Model]
        Cache[(Cache / Index)]
        Sub --> ReadModel
        ReadModel --> Cache
    end
    Cmd --> Handler
    MQ --> Sub
    Query[Query] --> ReadModel
```

### Principles

1. **Commands**: Change state; return only success/failure or id
2. **Queries**: Read state; never modify; can use different store than write side
3. **Separate models**: Write model (normalized, transactional); read model (denormalized, optimized for queries)

### When to Use

- Read and write have very different scale or shape (e.g., search vs. upload)
- Different consistency requirements (strong for write, eventual for read)
- Complex query needs (full-text, aggregations) separate from transactional DB

### Structure

```
Write Side:  API → Command Handler → Domain → Repository → Primary DB
                    ↓ (publish event)
Read Side:   Event Handler → Read Model → Search Index / Read DB / Cache
Query API → Read Model (OpenSearch, replica, cache)
```

---

## API Gateway Pattern

```mermaid
graph TB
    Client[Clients]
    GW[API Gateway<br/>Auth, Rate Limit, SSL]
    S1[Service 1]
    S2[Service 2]
    S3[Service 3]
    Client --> GW
    GW -->|Route| S1
    GW -->|Route| S2
    GW -->|Route| S3
    style GW fill:#e3f2fd
```

### Responsibilities

- **Routing**: Route requests to correct backend service
- **Authentication/Authorization**: Validate JWT, API keys; enforce RBAC
- **Rate limiting**: Per user/client/app (e.g., 100 req/min)
- **SSL termination**: TLS at gateway; mTLS to backends
- **Request/response transformation**: Versioning, aggregation (BFF-style)
- **Observability**: Centralized logging, metrics, tracing

### When to Use

- Multiple backend services; single entry point for clients
- Need consistent auth, rate limiting, and monitoring at edge

### Don’t Put in Gateway

- Business logic
- Orchestration of multiple services (prefer BFF or backend orchestration)
- Heavy payload handling (stream to backend)

---

## Saga Pattern (Distributed Transactions)

```mermaid
graph TB
    subgraph Choreography["Choreography"]
        E1[Event 1] --> S1[Service A]
        S1 --> E2[Event 2]
        E2 --> S2[Service B]
        S2 --> E3[Event 3]
    end
    subgraph Orchestration["Orchestration"]
        Orch[Saga Orchestrator]
        Orch --> C1[Command to A]
        Orch --> C2[Command to B]
        Orch --> C3[Compensation]
    end
```

### Problem

No single DB transaction across services; need consistency across boundaries.

### Patterns

1. **Choreography**: Each service reacts to events and publishes its own; no central coordinator
   - Pros: Loose coupling
   - Cons: Hard to reason about; compensating actions spread across services

2. **Orchestration**: Central saga orchestrator sends commands to services and runs compensation on failure
   - Pros: Clear flow and compensation in one place
   - Cons: Orchestrator is a single point of dependency

### Compensation

- Each step has a compensating action (e.g., “reserve inventory” → “release reservation”)
- Design for eventual consistency and idempotency (retries safe)

### When to Use

- Cross-service workflows (e.g., order → payment → inventory → shipping)
- Prefer choreography for simple flows; orchestration when flow is complex or compensation is critical

---

## Circuit Breaker & Resilience

```mermaid
stateDiagram-v2
    [*] --> Closed
    Closed --> Open: Failures >= threshold
    Open --> HalfOpen: Timeout elapsed
    HalfOpen --> Closed: Request succeeds
    HalfOpen --> Open: Request fails
```

### Circuit Breaker States

- **Closed**: Requests pass; failures counted
- **Open**: Requests fail fast (no call to failing dependency); after timeout → half-open
- **Half-Open**: Limited requests; success → closed, failure → open

### Related Patterns

- **Retry with backoff**: Exponential/jittered backoff; idempotent operations
- **Bulkhead**: Isolate thread pools/connections per dependency (one failure doesn’t starve others)
- **Timeout**: Every outbound call has a timeout
- **Fallback**: Default response or cached value when dependency fails

### When to Use

- Any call to external service or another microservice
- Use library (e.g., Resilience4j, Polly) or service mesh (Istio retries/timeouts)

---

## Repository Pattern

```mermaid
graph LR
    App[Application / Domain]
    Port[Repository Interface]
    Impl[Repository Impl]
    DB[(Database)]
    App --> Port
    Port -.implements.-> Impl
    Impl --> DB
    style Port fill:#e8f5e9
```

### Principles

1. **Abstraction over persistence**: Domain uses `DocumentRepository` interface, not DB client
2. **Collection-like interface**: `getById(id)`, `save(entity)`, `delete(id)`, optional `findBy(criteria)`
3. **Unit of Work** (optional): Group multiple repository operations in one transaction

### In Hexagonal Architecture

- Repository interface is an **outbound port** (in application layer)
- Implementation is an **adapter** (e.g., PostgresRepository, DynamoDBRepository)
- Domain and application never import DB or ORM

### When to Use

- Any persistence (DB, cache, object store) so domain stays free of infrastructure
- Makes testing and swapping storage easier

---

## Strangler Fig & Anti-Corruption Layer (ACL)

```mermaid
graph LR
    Client[Client]
    Router[Router / Gateway]
    Legacy[Legacy System]
    New[New System]
    ACL[Anti-Corruption Layer]
    Client --> Router
    Router -->|old paths| Legacy
    Router -->|new paths| New
    New --> ACL
    ACL --> Legacy
```

### Strangler Fig

- Gradually replace legacy system by routing new features to new system; keep legacy for old paths until migrated
- Use API Gateway or router to direct traffic by path, header, or feature flag

### Anti-Corruption Layer

- Adapter between your domain model and external/legacy model
- Translate inbound/outbound so your domain stays clean and stable
- Use in: third-party APIs, legacy services, different bounded contexts

### When to Use

- Migration from monolith to microservices
- Integrating with systems that have different models or quality attributes

---

## Backend for Frontend (BFF)

```mermaid
graph TB
    subgraph Clients
        Web[Web App]
        Mobile[Mobile App]
    end
    subgraph BFF
        WebBFF[Web BFF]
        MobileBFF[Mobile BFF]
    end
    subgraph Services
        S1[Service 1]
        S2[Service 2]
        S3[Service 3]
    end
    Web --> WebBFF
    Mobile --> MobileBFF
    WebBFF --> S1
    WebBFF --> S2
    MobileBFF --> S2
    MobileBFF --> S3
```

### Principles

- One backend service per frontend type (e.g., web BFF, mobile BFF)
- BFF aggregates and shapes data from multiple microservices for that client
- Reduces round-trips and protocol mismatch (e.g., REST/graphql tailored to UI)

### When to Use

- Multiple client types with different data/UX needs
- Want to keep microservices generic and push client-specific logic to BFF

### Don’t

- Put core business logic in BFF (orchestration and mapping only)
- Share one BFF for all clients if their needs diverge a lot

---

## Idempotency Pattern

```mermaid
sequenceDiagram
    participant C as Client
    participant API as API
    participant Store as Idempotency Store
    C->>API: Request + Idempotency-Key
    API->>Store: Check key
    alt Key exists
        Store-->>API: Stored response
        API-->>C: Return cached response
    else New key
        API->>API: Process request
        API->>Store: Store key + response
        API-->>C: Return response
    end
```

### Principles

- **Idempotent operations**: Same request (identified by idempotency key) applied multiple times has same effect as once
- Client sends `Idempotency-Key: <uuid>` (e.g., on POST); server stores key + result; duplicate requests return stored result

### When to Use

- Payments, orders, document uploads, any operation that must not be applied twice
- Essential with retries and at-least-once delivery (events, queues)

### Implementation

- Store idempotency key in DB or cache with TTL
- On duplicate key: return same response (and same status code) as first request
- Use natural keys where possible (e.g., document id + version)

---

## Outbox Pattern (Reliable Event Publishing)

```mermaid
sequenceDiagram
    participant App as Application
    participant DB as Database
    participant Outbox as Outbox Table
    participant Poll as Publisher
    participant MQ as Message Broker
    App->>DB: Begin transaction
    App->>DB: Write business entity
    App->>Outbox: Write event to outbox
    App->>DB: Commit
    Poll->>Outbox: Read unpublished events
    Poll->>MQ: Publish event
    Poll->>Outbox: Mark published
```

### Problem

Publishing to message broker in same transaction as DB write can fail (dual-write, ordering, exactly-once issues).

### Solution

1. In same DB transaction: write business entity + write event to `outbox` table
2. Separate process (or CDC) reads outbox and publishes to broker
3. Mark outbox row as published (or delete); retry on failure
4. Consumers can be at-least-once; design for idempotency

### When to Use

- Event-driven systems where events must not be lost and must align with DB state
- When you need reliable, ordered event publishing from a service

---

## Domain-Driven Design (DDD) Concepts

```mermaid
graph TB
    subgraph BC1["Bounded Context: Ordering"]
        Aggregate1[Aggregate Root]
        Entity1[Entities]
        Aggregate1 --> Entity1
    end
    subgraph BC2["Bounded Context: Shipping"]
        Aggregate2[Aggregate Root]
        Entity2[Entities]
        Aggregate2 --> Entity2
    end
    BC1 -->|Events| BC2
    BC2 -->|Events| BC1
```

### Bounded Context

- Explicit boundary of a model and ubiquitous language
- One microservice often = one bounded context (or a few cohesive ones)
- Map context to services in HLD and ADRs

### Aggregates

- Cluster of entities with one aggregate root; external references by root id only
- Consistency boundary: changes within aggregate in one transaction
- Keep aggregates small; use events for cross-aggregate consistency

### Ubiquitous Language

- Same terms in code, docs, and conversations (e.g., Document, Upload, Version)
- Use in naming: entities, use cases, APIs, events

### When to Use

- Complex domains; multiple teams; need clear boundaries and language
- Complements Hexagonal: domain layer = DDD domain model; ports = application services and repositories

---

## Sidecar & Service Mesh

```mermaid
graph LR
    subgraph Pod
        App[Application]
        Sidecar[Sidecar Proxy<br/>mTLS, Retry, Metrics]
    end
    App --> Sidecar
    Sidecar --> Mesh[Service Mesh]
    Mesh --> Other[Other Pods]
```

### Sidecar

- Proxy (e.g., Envoy) next to each service pod; all traffic in/out goes through sidecar
- Used for: mTLS, retries, timeouts, metrics, access control

### Service Mesh (e.g., Istio, Linkerd)

- Control plane + sidecars
- Features: mTLS, traffic splitting (canary), retries/timeouts, observability
- Keep application code free of transport/security logic; mesh handles it

### When to Use

- Microservices with strict security (mTLS) and consistent resilience/observability
- Prefer mesh over baking all of this into each service

---

# Part III — Infrastructure

## Infrastructure Patterns

```mermaid
graph TB
    subgraph Source["Source of Truth"]
        Git[Git Repo]
        IaC[Terraform / IaC]
    end
    subgraph Pipeline["CI/CD"]
        Plan[terraform plan]
        Apply[terraform apply]
        Scan[Security Scan]
    end
    subgraph Cloud["Cloud"]
        VPC[VPC]
        K8s[Kubernetes]
        DB[(Database)]
    end
    Git --> IaC
    IaC --> Plan
    Plan --> Apply
    Apply --> Scan
    Apply --> Cloud
```

### Infrastructure as Code (IaC)

#### Principles

1. **Declarative Configuration**: Define desired state, not steps (Terraform, CloudFormation, Pulumi)
2. **Version Control**: All infrastructure configs in Git; changes via PRs
3. **Idempotency**: Apply same config multiple times = same result
4. **Modularity**: Reusable modules (e.g., VPC module, RDS module)

#### When to Use

- Any cloud infrastructure (AWS, Azure, GCP)
- Need reproducibility, auditability, and rollback
- Multiple environments (dev, staging, prod)

#### Structure

```
terraform/
├── modules/          # Reusable modules
│   ├── vpc/
│   ├── eks/
│   └── rds/
├── environments/     # Environment-specific configs
│   ├── dev/
│   ├── staging/
│   └── prod/
└── main.tf           # Root module
```

---

### GitOps Pattern

#### Principles

1. **Git as Source of Truth**: Desired state in Git (Kubernetes manifests, Helm charts)
2. **Automated Sync**: Tool (ArgoCD, Flux) watches Git and applies changes to cluster
3. **Pull-based**: Cluster pulls from Git (not push from CI/CD)
4. **Declarative**: Define what you want, not how to get there

#### When to Use

- Kubernetes deployments
- Need audit trail and rollback capability
- Multiple clusters/environments

#### Flow

```
Developer → Push to Git → GitOps Tool (ArgoCD) → Kubernetes Cluster
                              ↓
                        Sync Status & Health
```

---

### CI/CD Pipeline Patterns

#### Continuous Integration (CI)

- **Automated Testing**: Unit, integration, e2e tests on every commit
- **Build & Package**: Build Docker images, publish to registry
- **Security Scanning**: SAST (Snyk, Trivy), dependency scanning, SBOM generation
- **Quality Gates**: Code coverage, linting, security thresholds

#### Continuous Deployment (CD)

- **Blue-Green Deployment**: Two identical environments; switch traffic
- **Canary Deployment**: Gradual rollout (10% → 50% → 100%)
- **Rolling Updates**: Kubernetes default; replace pods incrementally
- **Feature Flags**: Toggle features without deployment

#### Pipeline Stages

```
Source → Build → Test → Security Scan → Package → Deploy → Verify
```

---

### Containerization Patterns

#### Multi-Stage Builds

- **Builder Stage**: Compile/build application (includes build tools)
- **Runtime Stage**: Copy artifacts only; minimal base image (alpine)
- **Benefits**: Smaller images, fewer vulnerabilities, faster pulls

#### Container Best Practices

- **Non-root User**: Run as non-root (UID 1001+)
- **Read-only Filesystem**: Mount tmpfs for writable dirs only
- **Health Checks**: `/health` and `/ready` endpoints
- **Resource Limits**: CPU/memory requests and limits
- **Single Process**: One process per container (use init system if needed)

---

### Orchestration Patterns

#### Kubernetes Patterns

- **Deployment**: Stateless app replicas with rolling updates
- **StatefulSet**: Stateful apps with stable network identity
- **DaemonSet**: One pod per node (e.g., monitoring agent)
- **Job/CronJob**: One-time or scheduled tasks
- **Horizontal Pod Autoscaler (HPA)**: Scale based on CPU/memory/custom metrics
- **Vertical Pod Autoscaler (VPA)**: Adjust resource requests/limits

#### Service Discovery

- **Kubernetes DNS**: Services discoverable via `<service-name>.<namespace>.svc.cluster.local`
- **Service Mesh**: Istio/Linkerd provide advanced discovery and load balancing
- **External Services**: Use ExternalName or Endpoints for external resources

---

### Observability Infrastructure

#### Three Pillars

1. **Metrics**: Prometheus (time-series), CloudWatch, Datadog
   - Counter, Gauge, Histogram, Summary
   - Alerting rules (AlertManager, PagerDuty)

2. **Logging**: Centralized log aggregation
   - ELK Stack (Elasticsearch, Logstash, Kibana)
   - CloudWatch Logs, Splunk, Loki
   - Structured JSON logs with correlation IDs

3. **Tracing**: Distributed tracing
   - Jaeger, Zipkin, AWS X-Ray, Tempo
   - OpenTelemetry for instrumentation

#### When to Use

- Microservices (need distributed observability)
- Debugging production issues
- Performance optimization
- Compliance (audit logs)

---

### Disaster Recovery & Backup Patterns

#### Backup Strategies

- **3-2-1 Rule**: 3 copies, 2 different media, 1 offsite
- **Automated Backups**: Scheduled DB backups, S3 versioning
- **Point-in-Time Recovery**: RDS PITR, database transaction logs
- **Cross-Region Replication**: S3 replication, DB replicas

#### DR Patterns

- **Multi-AZ**: High availability within region
- **Multi-Region**: Disaster recovery across regions
- **RTO/RPO**: Define Recovery Time Objective and Recovery Point Objective
- **Chaos Engineering**: Test failure scenarios (Chaos Monkey, Gremlin)

---

# Part IV — Software Architecture Styles

## Software Architecture Patterns

```mermaid
graph TB
    subgraph Styles["Architecture Styles"]
        Layered[Layered]
        MVC[MVC]
        Clean[Clean]
        Onion[Onion]
        Serverless[Serverless]
        Monolith[Monolith]
    end
    Layered --> Presentation[Presentation]
    Layered --> Domain[Domain]
    MVC --> Model[Model]
    MVC --> View[View]
    MVC --> Controller[Controller]
    Clean --> Entities[Entities]
    Clean --> UseCases[Use Cases]
```

### Layered Architecture

#### Structure

```
Presentation Layer (Controllers, Views)
    ↓
Application Layer (Use Cases, Services)
    ↓
Domain Layer (Business Logic, Entities)
    ↓
Infrastructure Layer (Database, External APIs)
```

#### When to Use

- Simple CRUD applications
- Monolithic applications
- Team starting with basic structure

#### Limitations

- Tight coupling between layers
- Hard to test in isolation
- Violates dependency rule (lower layers depend on higher)

---

### MVC (Model-View-Controller)

#### Components

- **Model**: Business logic and data (domain entities)
- **View**: Presentation (UI, API response formatting)
- **Controller**: Handles input, coordinates Model and View

#### When to Use

- Web applications (Spring MVC, Rails, Django)
- Clear separation of concerns
- UI-heavy applications

#### Variations

- **MVP** (Model-View-Presenter): View is passive; Presenter handles logic
- **MVVM** (Model-View-ViewModel): ViewModel binds to View (data binding)

---

### Clean Architecture

#### Layers (Inside → Out)

1. **Entities**: Enterprise-wide business rules
2. **Use Cases**: Application-specific business rules
3. **Interface Adapters**: Controllers, Presenters, Gateways
4. **Frameworks & Drivers**: DB, Web, UI frameworks

#### Dependency Rule

- Dependencies point inward (toward entities)
- Outer layers depend on inner layers
- Inner layers have no knowledge of outer layers

#### When to Use

- Complex business logic
- Need independence from frameworks
- Long-term maintainability

---

### Onion Architecture

#### Structure

```
Domain Core (Entities, Value Objects)
    ↓
Domain Services (Business Logic)
    ↓
Application Services (Use Cases)
    ↓
Infrastructure (DB, External APIs)
```

#### Principles

- **Dependency Inversion**: Dependencies point inward
- **Domain Independence**: Domain has no external dependencies
- **Testability**: Easy to test domain without infrastructure

#### When to Use

- Domain-driven design
- Complex business domains
- Need framework independence

---

### Serverless Architecture

#### Patterns

- **Function as a Service (FaaS)**: AWS Lambda, Azure Functions, Google Cloud Functions
- **Backend as a Service (BaaS)**: Firebase, AWS Amplify
- **Event-Driven**: Triggered by events (S3 upload, API Gateway, SQS)

#### When to Use

- Sporadic workloads (cost-effective)
- Event-driven processing
- Microservices with low coupling
- Rapid prototyping

#### Limitations

- Cold starts
- Execution time limits
- Vendor lock-in
- Debugging complexity

---

### Monolithic Architecture

#### Characteristics

- Single deployable unit
- Shared database
- Tightly coupled components
- Single technology stack

#### When to Use

- Small teams
- Simple applications
- Rapid development
- Startups/MVPs

#### Migration Path

- **Modular Monolith**: Extract modules, keep single deploy
- **Strangler Fig**: Gradually replace with microservices

---

### Event Sourcing

#### Principles

- **Store Events, Not State**: Append-only event log
- **Rebuild State**: Replay events to reconstruct current state
- **Immutable History**: Events never change; append new events for corrections
- **Time Travel**: Query state at any point in time

#### When to Use

- Audit requirements (compliance)
- Complex domain with many state transitions
- Need to replay events (debugging, analytics)
- Event-driven architecture

#### Structure

```
Command → Domain → Event Store (append event)
                    ↓
            Event Handlers → Read Models
```

---

# Part V — Alignment

## Alignment: Infrastructure & Software Architecture

```mermaid
graph TB
    subgraph Software["Software Architecture"]
        Hex[Hexagonal]
        MS[Microservices]
        Events[Event-Driven]
    end
    subgraph Infra["Infrastructure"]
        K8s[Kubernetes]
        Mesh[Service Mesh]
        MQ[Message Broker]
    end
    Hex --> K8s
    Hex --> Mesh
    MS --> K8s
    MS --> Mesh
    Events --> MQ
    Infra -.aligns with.-> Software
```

### How They Work Together

#### 1. Application Architecture → Infrastructure Requirements

**Hexagonal Architecture** requires:
- **Containerization**: Each service in its own container
- **Service Mesh**: mTLS for inter-service communication (ports/adapters)
- **Orchestration**: Kubernetes for service discovery and scaling
- **Observability**: Distributed tracing across service boundaries

**Microservices** require:
- **Load Balancing**: API Gateway or service mesh
- **Service Discovery**: Kubernetes DNS or service mesh
- **Configuration Management**: ConfigMaps, Secrets, or external config service
- **CI/CD**: Independent deployment pipelines per service

**Event-Driven** requires:
- **Message Broker**: Kafka, SQS/SNS, RabbitMQ
- **Event Store**: For event sourcing (optional)
- **Dead Letter Queues**: Handle failed event processing
- **Monitoring**: Track event processing latency and failures

---

#### 2. Infrastructure Patterns → Software Design Decisions

**GitOps** enables:
- **Infrastructure as Code**: Terraform modules align with service boundaries
- **Environment Parity**: Same infrastructure configs across dev/staging/prod
- **Rollback Capability**: Git history = infrastructure history

**Containerization** enables:
- **Stateless Services**: Containers can be replaced without data loss
- **Horizontal Scaling**: Add more containers, not bigger servers
- **Portability**: Run same container anywhere (dev, cloud, on-prem)

**Service Mesh** enables:
- **Language Agnostic**: Services in any language; mesh handles communication
- **Security by Default**: mTLS without code changes
- **Observability**: Metrics, logs, traces without instrumentation code

---

#### 3. Alignment Checklist

When designing architecture, ensure:

**Software Architecture:**
- ✅ Service boundaries match business capabilities
- ✅ Domain model aligns with bounded contexts (DDD)
- ✅ Ports/adapters enable infrastructure swapping
- ✅ Events align with infrastructure message broker

**Infrastructure:**
- ✅ Infrastructure modules match service boundaries
- ✅ Network policies enforce service boundaries
- ✅ CI/CD pipelines align with service independence
- ✅ Observability covers all service interactions

**Security:**
- ✅ Zero-trust network aligns with service mesh
- ✅ Encryption (at rest/in transit) aligns with KMS/key management
- ✅ RBAC aligns with service-to-service auth (mTLS)

**Compliance:**
- ✅ Audit logs align with event sourcing (if used)
- ✅ Backup/DR aligns with data persistence patterns
- ✅ Security scanning aligns with CI/CD gates

---

#### 4. Example: Complete Alignment

**Software Architecture:**
```
Document Upload Service (Hexagonal)
├── Domain: Document entity, validation rules
├── Application: UploadDocumentUseCase
├── Ports: UploadPort, StoragePort, VirusScannerPort
└── Adapters: REST, S3, Virus Scanner API
```

**Infrastructure:**
```
Kubernetes Deployment
├── Container: document-upload-service:1.0.0
├── Service: ClusterIP (internal)
├── NetworkPolicy: Allow from API Gateway only
├── HPA: Scale 3-10 pods based on CPU
└── Service Mesh: mTLS to Storage Service
```

**CI/CD:**
```
GitHub Actions Pipeline
├── Build: Docker image with multi-stage build
├── Test: Unit tests (domain), integration tests (adapters)
├── Security: Trivy scan, Snyk dependency scan
├── Deploy: ArgoCD syncs to Kubernetes (GitOps)
└── Verify: Health check, smoke tests
```

**Observability:**
```
Prometheus → Metrics (request rate, latency)
CloudWatch Logs → Structured logs with correlation IDs
Jaeger → Distributed tracing (REST → Upload Service → S3)
AlertManager → Alert on error rate > 5%
```

**All Aligned:**
- ✅ Service boundary = Kubernetes namespace
- ✅ Ports = Service mesh routes
- ✅ Adapters = Infrastructure dependencies (S3, DB)
- ✅ Events = Message broker topics
- ✅ Domain = Testable without infrastructure

---

# Part VI — Modern Patterns (2024–2025)

## Modern Architecture Patterns (2024-2025)

```mermaid
graph TB
    subgraph Modern["2024-2025 Patterns"]
        Dapr[Dapr]
        Platform[Platform Eng / IDP]
        FinOps[FinOps as Code]
        WASM[WASM Edge]
        AI[AI/ML Integration]
    end
    Dapr --> PubSub[Pub/Sub]
    Dapr --> State[State]
    Dapr --> Invoke[Service Invoke]
    Platform --> GoldenPath[Golden Paths]
    FinOps --> Cost[Cost Governance]
```

### Dapr (Distributed Application Runtime)

#### Principles

1. **Language-Agnostic**: Build distributed apps in any language/framework
2. **Building Blocks**: Pre-built components for common distributed app challenges
3. **Sidecar Pattern**: Runs alongside application, handles cross-cutting concerns
4. **Portability**: Run on Kubernetes, VMs, or edge devices

#### Core Building Blocks (Most Used)

- **Publish & Subscribe** (86% adoption): Event-driven messaging
- **Service Invocation** (78%): Service-to-service communication with retries/timeouts
- **State Management** (74%): Abstracted state stores (Redis, Cosmos DB, etc.)
- **Workflow API**: Long-running orchestration workflows
- **Bindings**: Connect to external systems (databases, queues, APIs)
- **Secrets Management**: Secure secret access
- **Configuration**: Dynamic configuration management

#### When to Use

- Microservices needing consistent patterns across languages
- Event-driven architectures
- Multi-cloud deployments
- Edge computing scenarios
- Need abstraction over infrastructure (message brokers, state stores)

#### Adoption Stats (2025)

- 49% of organizations running Dapr in production
- 72% use it for mission-critical applications
- 40,000+ organizations actively using Dapr

---

### Platform Engineering & Internal Developer Platform (IDP)

#### Principles

1. **Product Mindset**: Platform as a product managed by dedicated teams
2. **Golden Paths**: Pre-configured, opinionated workflows for common use cases
3. **Self-Service**: Developers provision infrastructure without tickets
4. **Developer Experience**: Reduce cognitive load, maintain context

#### Core Components

- **Developer Portal**: Single pane of glass for all platform capabilities
- **CI/CD Integration**: Automated pipelines for common patterns
- **Infrastructure Automation**: IaC templates for golden paths
- **Observability**: Built-in monitoring and logging
- **Security**: Built-in security policies and compliance
- **Cost Management**: Showback/chargeback, cost optimization

#### Golden Paths Examples

- Serverless workloads (Lambda, Functions)
- Container deployments (ECS, EKS)
- Database provisioning
- API gateway setup
- Monitoring and alerting

#### When to Use

- Multiple development teams
- Need standardization and governance
- Want to reduce infrastructure complexity for developers
- Scaling DevOps practices across organization

---

### FinOps as Code (FaC)

#### Principles

1. **Cost as First-Class Concern**: Cost optimization embedded in engineering workflows
2. **Automated Cost Governance**: Policy-as-code for cost controls
3. **Right-Sizing Automation**: Automatic resource optimization
4. **Showback/Chargeback**: Cost visibility and accountability

#### Patterns

- **Cost Tags**: Enforce mandatory tags for cost allocation
- **Resource Right-Sizing**: Automatic instance type optimization
- **Reserved Instance Management**: Automated RI purchase recommendations
- **Idle Resource Detection**: Automatic shutdown of unused resources
- **Cost Budgets**: Automated alerts and actions on budget thresholds

#### When to Use

- Cloud spending > $1M/year
- Multiple teams/accounts
- Need cost accountability
- Want to optimize without manual intervention

#### Impact

- 10-20% untapped savings opportunities typically identified
- $120B potential value globally (2025 projection)

---

### Infrastructure Orchestration

#### Beyond Simple Automation

**Orchestration** coordinates multiple tasks into controlled workflows:
- Provisioning → Validation → Deployment → Verification
- Environment-specific workflows (dev → staging → prod)
- Approval gates and policy enforcement
- Drift detection and auto-remediation

#### Key Components

- **Workflow Engine**: Coordinates tasks (Terraform, Ansible, custom scripts)
- **Policy Enforcement**: OPA, Sentinel, or custom policies
- **State Management**: Centralized state with locking
- **Multi-Environment Support**: Same workflow, different configs
- **Rollback Capability**: Automated rollback on failure

#### When to Use

- Complex multi-step deployments
- Multiple environments with different requirements
- Need approval gates and audit trails
- Want automated drift remediation

---

### Multi-Cloud Architecture

#### Principles

1. **Cloud Agnostic**: Avoid vendor lock-in
2. **Best-of-Breed**: Use best service from each cloud
3. **Resilience**: Failover across clouds
4. **Cost Optimization**: Leverage pricing differences

#### Patterns

- **Cloud-Native Abstractions**: Kubernetes, Dapr, CNCF projects
- **Multi-Cloud Networking**: VPN, Direct Connect, Cloud Interconnect
- **Data Replication**: Cross-cloud data sync
- **Identity Federation**: Single sign-on across clouds
- **Cost Management**: Unified FinOps across clouds

#### When to Use

- Vendor lock-in concerns
- Regulatory requirements (data residency)
- Need redundancy across regions/clouds
- Want to optimize costs across providers

---

### WebAssembly (WASM) Edge Computing

#### Principles

1. **Sandboxed Execution**: Secure, isolated runtime
2. **Fast Startup**: Milliseconds vs seconds (containers)
3. **Language Agnostic**: Write in Rust, Go, C++, AssemblyScript
4. **Small Footprint**: KB vs MB (containers)

#### Architecture Patterns

- **Edge Functions**: Run WASM at CDN edge (Cloudflare Workers, Fastly)
- **Plugin System**: Extensible applications with WASM plugins
- **Microservices**: Lightweight microservices at edge
- **Distributed Monolith**: Single binary, distributed execution

#### When to Use

- Low-latency requirements (< 50ms)
- Edge computing needs
- Security-sensitive workloads (sandboxed)
- Cost optimization (pay per execution, not per hour)

#### Advantages Over Containers

- Faster cold starts (milliseconds)
- Smaller binary size
- Better security isolation
- Lower resource usage

---

### AI/ML Integration Patterns

#### MLOps Architecture

- **Model Training Pipeline**: Automated training, validation, versioning
- **Model Serving**: Real-time inference (SageMaker, Vertex AI, Azure ML)
- **Feature Stores**: Centralized feature management
- **Model Monitoring**: Drift detection, performance monitoring
- **A/B Testing**: Model comparison and gradual rollout

#### Patterns

- **Batch Inference**: Scheduled predictions on large datasets
- **Real-Time Inference**: Low-latency predictions (< 100ms)
- **Streaming Inference**: Process data streams in real-time
- **Edge AI**: Run models at edge devices

#### When to Use

- Need ML predictions in production
- Multiple models/versions
- Need model governance and compliance
- Real-time decision making

---

### Shift-Left Security Patterns

#### Principles

1. **Security Early**: Security checks in development, not production
2. **Automated Scanning**: SAST, DAST, dependency scanning in CI/CD
3. **Policy as Code**: Security policies enforced automatically
4. **Developer Education**: Security training and feedback loops

#### Patterns

- **SAST (Static Analysis)**: Code scanning before commit/merge
- **Dependency Scanning**: Snyk, Dependabot, OWASP Dependency-Check
- **Container Scanning**: Trivy, Clair, Twistlock
- **Infrastructure Scanning**: Checkov, Terrascan, TFLint
- **Secrets Detection**: GitGuardian, TruffleHog
- **SBOM Generation**: Software Bill of Materials for compliance

#### When to Use

- Compliance requirements (NIS2, ISO27001)
- Need to catch vulnerabilities early
- Want to reduce security debt
- DevSecOps culture

---

### Cost Optimization Patterns

#### Right-Sizing

- **Automatic Instance Recommendations**: AWS Compute Optimizer, Azure Advisor
- **Spot Instances**: Use spot for fault-tolerant workloads
- **Reserved Instances**: Commit to 1-3 year terms for discounts
- **Savings Plans**: Flexible commitment for compute usage

#### Resource Lifecycle

- **Auto-Shutdown**: Stop dev/test environments after hours
- **Scheduled Scaling**: Scale down during off-hours
- **Resource Tagging**: Enforce tags for cost allocation
- **Cost Anomaly Detection**: Alert on unusual spending

#### When to Use

- Cloud spending optimization
- Need to reduce waste
- Want automated cost management
- Multi-team accountability

---

### Observability-Driven Development

#### Principles

1. **Observability First**: Design with observability in mind
2. **Correlation IDs**: Track requests across services
3. **Structured Logging**: JSON logs with consistent schema
4. **Metrics as Code**: Define metrics alongside code

#### Patterns

- **OpenTelemetry**: Standardized instrumentation
- **Distributed Tracing**: End-to-end request tracing
- **SLI/SLO/SLA**: Service level indicators, objectives, agreements
- **Error Budgets**: Track error rates against SLOs
- **Synthetic Monitoring**: Proactive health checks

#### When to Use

- Microservices architectures
- Need to debug production issues
- Want proactive alerting
- Need to measure user experience

---

# Part VII — Data, API & Caching

## Database Patterns

```mermaid
graph TB
    subgraph Sharding["Sharding"]
        App[Application]
        S1[Shard 1]
        S2[Shard 2]
        S3[Shard 3]
        App --> S1
        App --> S2
        App --> S3
    end
    subgraph Replication["Replication"]
        Primary[(Primary)]
        Replica1[(Replica 1)]
        Replica2[(Replica 2)]
        Primary --> Replica1
        Primary --> Replica2
    end
```

### Database Sharding

#### Principles

1. **Horizontal Partitioning**: Distribute rows across multiple databases/servers
2. **Sharding Key**: Determines which shard stores the data
3. **Independent Scaling**: Each shard scales independently
4. **Data Locality**: Related data on same shard for performance

#### Sharding Strategies

- **Range-Based**: Data partitioned by range (e.g., user IDs 1-1000 on shard 1)
- **Hash-Based**: Hash function determines shard (e.g., hash(user_id) % num_shards)
- **Geo-Based**: Geographic distribution (e.g., US users → US shard)
- **Directory-Based**: Lookup table maps keys to shards

#### When to Use

- Database too large for single server
- Need horizontal scalability
- Can partition data logically
- Acceptable to have cross-shard joins complexity

#### Challenges

- Cross-shard queries are complex
- Resharding is difficult
- Data rebalancing needed as data grows
- Transaction consistency across shards

---

### Database Replication

#### Patterns

1. **Master-Slave (Primary-Replica)**:
   - Master handles writes, replicas serve reads
   - Replicas replicate from master asynchronously
   - Read scaling, disaster recovery

2. **Multi-Master**:
   - All nodes can perform writes
   - Conflict resolution required
   - Better write availability

3. **Consensus-Based** (Raft, Paxos):
   - Leader-follower with consensus protocol
   - Strong consistency guarantees
   - Used by distributed databases (YugabyteDB, CockroachDB)

#### When to Use

- Need high availability
- Read-heavy workloads
- Disaster recovery requirements
- Geographic distribution

---

### Database Partitioning

#### Types

- **Horizontal Partitioning**: Split rows (e.g., orders by date range)
- **Vertical Partitioning**: Split columns (e.g., frequently accessed vs. rarely accessed columns)

#### When to Use

- Large tables affecting query performance
- Can partition by access patterns
- Want to optimize storage

---

## Caching Patterns

```mermaid
sequenceDiagram
    participant App
    participant Cache
    participant DB
    App->>Cache: get(key)
    alt Cache hit
        Cache-->>App: value
    else Cache miss
        Cache-->>App: null
        App->>DB: read
        DB-->>App: value
        App->>Cache: set(key, value)
        App-->>App: return value
    end
```

### Cache-Aside (Lazy Loading)

#### How It Works

1. Application checks cache first
2. Cache hit → return data
3. Cache miss → fetch from database, store in cache, return data

#### Advantages

- Simple to implement
- Cache only stores requested data (cost-effective)
- Immediate performance gains

#### Disadvantages

- Cache miss adds latency (extra roundtrip)
- Cache can become stale if data updated elsewhere

#### When to Use

- Read-heavy workloads
- Data can tolerate eventual consistency
- Want simple implementation

---

### Write-Through

#### How It Works

1. Application writes to both cache and database simultaneously
2. Cache always consistent with database
3. Subsequent reads are fast (cache hit)

#### Advantages

- Cache always up-to-date
- No stale data issues
- Fast reads after writes

#### Disadvantages

- Write latency higher (two writes)
- Wasted cache writes if data rarely read

#### When to Use

- Write-heavy workloads where data is immediately read
- Need strong consistency
- Can tolerate higher write latency

---

### Write-Behind (Write-Back)

#### How It Works

1. Application writes to cache immediately
2. Cache queues write to database asynchronously
3. Database updated in batches later

#### Advantages

- Very fast writes (cache only)
- Batched database writes (efficient)
- Better write throughput

#### Disadvantages

- Risk of data loss if cache fails before database write
- Temporary inconsistency
- More complex implementation

#### When to Use

- Write-heavy workloads
- Can tolerate eventual consistency
- Need maximum write performance
- Have reliable cache persistence

---

## API Patterns

```mermaid
graph LR
    subgraph API["API Styles"]
        REST[REST<br/>Resources + HTTP]
        GraphQL[GraphQL<br/>Query language]
        gRPC[gRPC<br/>Binary + HTTP/2]
        tRPC[tRPC<br/>Type-safe TS]
    end
    Client[Client] --> REST
    Client --> GraphQL
    Client --> gRPC
    Client --> tRPC
```

### REST (Representational State Transfer)

#### Principles

- **Stateless**: Each request contains all information needed
- **Resource-Based**: URLs represent resources (e.g., `/api/v1/documents/{id}`)
- **HTTP Methods**: GET (read), POST (create), PUT (update), DELETE (delete)
- **HATEOAS**: Hypermedia as the engine of application state (optional)

#### When to Use

- CRUD operations
- Simple, well-understood pattern
- Need caching and standard HTTP features
- Public APIs

---

### GraphQL

#### Principles

- **Single Endpoint**: One endpoint for all queries
- **Client-Specified Queries**: Client requests exactly what it needs
- **Strongly Typed**: Schema defines types and relationships
- **Introspection**: Schema is queryable

#### Advantages

- Reduces over-fetching and under-fetching
- Single roundtrip for related data
- Strong type system
- Real-time subscriptions

#### Disadvantages

- Complex queries can impact performance
- Caching more complex than REST
- Over-engineering for simple CRUD

#### When to Use

- Mobile apps with bandwidth constraints
- Complex data relationships
- Need flexible queries
- Multiple client types with different data needs

---

### gRPC

#### Principles

- **Protocol Buffers**: Binary serialization (smaller than JSON)
- **HTTP/2**: Multiplexing, streaming, header compression
- **Strong Typing**: Interface definition language (IDL)
- **Streaming**: Unary, server streaming, client streaming, bidirectional

#### Advantages

- High performance (binary, HTTP/2)
- Strong typing and code generation
- Built-in streaming support
- Language-agnostic

#### Disadvantages

- Browser support limited (need gRPC-Web)
- Less human-readable than JSON
- Steeper learning curve

#### When to Use

- Microservices communication
- High-performance requirements
- Need streaming
- Internal APIs

---

### tRPC

#### Principles

- **Type-Safe**: End-to-end type safety (TypeScript)
- **No Code Generation**: Types inferred from server
- **Framework Agnostic**: Works with Next.js, Express, etc.
- **Developer Experience**: Autocomplete, type checking

#### When to Use

- TypeScript/JavaScript projects
- Want type safety without code generation
- Full-stack TypeScript applications
- Internal APIs

---

# Part VIII — Deployment, Testing, Security & Performance

## Testing Patterns

```mermaid
sequenceDiagram
    participant Consumer
    participant Pact
    participant Provider
    Consumer->>Pact: Define contract
    Pact->>Provider: Verify contract
    Provider->>Pact: Pass/Fail
    Note over Consumer,Provider: Consumer-driven contract testing
```

### Contract Testing

#### Principles

1. **Consumer-Driven Contracts**: Consumers define expectations
2. **Provider Verification**: Verify provider meets contracts
3. **Isolation**: Test integrations without full system deployment
4. **Versioning**: Handle contract evolution

#### Tools

- **Pact**: Consumer-driven contract testing
- **Spring Cloud Contract**: JVM-based contract testing
- **Pactflow**: Contract testing platform

#### When to Use

- Microservices architectures
- Need to test integrations in isolation
- Want to avoid brittle end-to-end tests
- Multiple teams working independently

---

### Chaos Engineering

#### Principles

1. **Hypothesis**: Form hypothesis about system behavior
2. **Experiment**: Inject faults (network latency, pod kills, etc.)
3. **Observe**: Monitor system response
4. **Learn**: Validate or refute hypothesis

#### Common Faults

- **Network**: Latency, partition, packet loss
- **Infrastructure**: Pod kills, node failures, disk failures
- **Application**: CPU throttling, memory limits
- **Time**: Clock skew

#### Tools

- **Chaos Mesh**: Kubernetes chaos engineering
- **Litmus**: Kubernetes chaos engineering
- **Gremlin**: Chaos engineering platform
- **AWS Fault Injection Simulator**: AWS-specific chaos

#### When to Use

- Production systems
- Need to validate resilience
- Want to find weaknesses before incidents
- High-availability requirements

---

## Deployment Patterns

```mermaid
graph TB
    subgraph BlueGreen["Blue-Green"]
        LB1[Load Balancer]
        Blue[Blue - Current]
        Green[Green - New]
        LB1 --> Blue
        LB1 -.switch.-> Green
    end
    subgraph Canary["Canary"]
        LB2[Load Balancer]
        Old[Old 90%]
        New[New 10%]
        LB2 --> Old
        LB2 --> New
    end
```

### Blue-Green Deployment

#### How It Works

1. **Two Identical Environments**: Blue (current) and Green (new)
2. **Deploy to Green**: Deploy new version to green environment
3. **Test Green**: Verify green environment works
4. **Switch Traffic**: Route all traffic from blue to green
5. **Rollback**: Switch back to blue if issues

#### Advantages

- Instant rollback
- Zero downtime
- Easy to test before switch

#### Disadvantages

- Double infrastructure cost during deployment
- Database migration complexity
- State synchronization needed

#### When to Use

- Critical production systems
- Need instant rollback capability
- Can afford double infrastructure

---

### Canary Deployment

#### How It Works

1. **Deploy to Subset**: Deploy new version to small percentage (e.g., 5%)
2. **Monitor**: Watch metrics, errors, performance
3. **Gradual Rollout**: Increase percentage (5% → 25% → 50% → 100%)
4. **Rollback**: Stop rollout if issues detected

#### Advantages

- Low risk (limited blast radius)
- Real production traffic testing
- Gradual validation

#### Disadvantages

- Multiple versions running simultaneously
- Monitoring complexity
- Slower rollout

#### When to Use

- High-risk changes
- Want to validate with real traffic
- Need gradual rollout

---

### Rolling Deployment

#### How It Works

1. **Gradual Replacement**: Replace instances one by one
2. **Maintain Capacity**: Keep service available during rollout
3. **Health Checks**: Verify new instances before removing old
4. **Automatic Rollback**: Rollback if health checks fail

#### Advantages

- No double infrastructure
- Continuous availability
- Kubernetes default

#### Disadvantages

- Multiple versions coexist temporarily
- Rollback slower than blue-green
- Potential compatibility issues

#### When to Use

- Kubernetes deployments
- Resource-constrained environments
- Standard deployment strategy

---

### Feature Flags (Feature Toggles)

#### Principles

1. **Runtime Control**: Enable/disable features without deployment
2. **Targeting**: Roll out to specific users, regions, percentages
3. **A/B Testing**: Test different variants
4. **Kill Switch**: Instant disable of problematic features

#### Types

- **Release Flags**: Control feature rollout
- **Experiment Flags**: A/B testing
- **Ops Flags**: Operational controls (kill switches)
- **Permission Flags**: User access control

#### Tools

- **LaunchDarkly**: Feature flag platform
- **Unleash**: Open-source feature flags
- **Flagsmith**: Feature flag service
- **Custom**: Redis, database, config files

#### When to Use

- Need to control feature rollout
- A/B testing requirements
- Want to decouple deployment from release
- Need kill switches

---

## Data Patterns

```mermaid
graph LR
    DB[(Database)]
    WAL[Transaction Log]
    CDC[CDC Connector]
    Stream[Event Stream]
    Consumer[Consumers]
    DB --> WAL
    WAL --> CDC
    CDC --> Stream
    Stream --> Consumer
```

### Change Data Capture (CDC)

#### Principles

1. **Real-Time Change Detection**: Capture database changes as they happen
2. **Transaction Log Reading**: Read from database transaction logs (WAL, redo logs)
3. **Event Streaming**: Publish changes to event stream (Kafka, etc.)
4. **Downstream Processing**: Consumers process changes in real-time

#### Use Cases

- Real-time data warehouse replication
- Audit logging and compliance
- Event-driven workflows
- Data synchronization
- Microservices data consistency

#### Tools

- **Debezium**: Open-source CDC platform
- **AWS DMS**: Database Migration Service
- **Confluent**: Kafka-based CDC
- **Fivetran**: Managed CDC

#### When to Use

- Need real-time data synchronization
- Event-driven architecture
- Audit/compliance requirements
- Microservices data consistency

---

### Event Streaming

#### Principles

1. **Append-Only Log**: Events appended, never modified
2. **Ordering**: Events ordered within partitions
3. **Replayability**: Can replay events from any point
4. **Multiple Consumers**: Multiple consumers read same stream

#### Patterns

- **Event Sourcing**: Store events, rebuild state
- **CQRS**: Separate write (events) and read (projections) models
- **Stream Processing**: Real-time processing (Kafka Streams, Flink)

#### When to Use

- Need audit trail
- Event-driven architecture
- Real-time processing
- Multiple consumers of same data

---

## Security Patterns

```mermaid
sequenceDiagram
    participant User
    participant Client
    participant AuthServer
    participant API
    User->>Client: Login
    Client->>AuthServer: Auth request
    AuthServer->>User: Consent
    User->>AuthServer: Approve
    AuthServer->>Client: Access token + ID token
    Client->>API: Request + token
    API->>API: Validate token
    API-->>Client: Response
```

### OAuth 2.0 & OpenID Connect (OIDC)

#### OAuth 2.0

- **Authorization Framework**: Delegated authorization
- **Flows**: Authorization Code, Client Credentials, Device Flow
- **Tokens**: Access tokens (short-lived), Refresh tokens
- **Scopes**: Fine-grained permissions

#### OpenID Connect (OIDC)

- **Identity Layer**: Built on OAuth 2.0
- **ID Tokens**: JWT containing user identity
- **UserInfo Endpoint**: Get user information
- **Standardized**: OpenID Foundation standard

#### Best Practices (RFC 9700, 2025)

- Use PKCE for public clients
- Sender-constrained tokens (mTLS, DPoP)
- Short-lived access tokens
- Secure token storage
- Validate tokens properly

#### When to Use

- Third-party authentication
- Single Sign-On (SSO)
- API authorization
- Mobile/web applications

---

### Mutual TLS (mTLS)

#### Principles

1. **Bidirectional Authentication**: Both client and server authenticate
2. **Certificate-Based**: X.509 certificates for identity
3. **Service Mesh**: Istio/Linkerd enforce mTLS automatically
4. **Zero-Trust**: No implicit trust, verify every connection

#### When to Use

- Service-to-service communication
- High-security requirements
- Zero-trust architecture
- Microservices security

---

## Performance Patterns

```mermaid
graph LR
    User[User]
    Edge[CDN Edge]
    Origin[Origin Server]
    User -->|1. Request| Edge
    Edge -->|2. Cache miss| Origin
    Origin -->|3. Response| Edge
    Edge -->|4. Cache + Response| User
    User -->|Next request| Edge
    Edge -->|Cache hit| User
```

### Content Delivery Network (CDN)

#### Principles

1. **Edge Caching**: Cache content at edge locations
2. **Geographic Distribution**: Serve from nearest edge
3. **Origin Offloading**: Reduce origin server load
4. **Dynamic Content**: Edge computing for dynamic content

#### Modern CDN Features (2024)

- Edge computing (Cloudflare Workers, AWS Lambda@Edge)
- Intelligent routing and load balancing
- Security features (DDoS protection, WAF)
- Analytics and monitoring
- HTTP/3 and QUIC support

#### When to Use

- Global user base
- Static assets (images, CSS, JS)
- Need low latency
- High traffic volumes

---

### Lazy Loading

#### Principles

1. **On-Demand Loading**: Load resources when needed
2. **Progressive Enhancement**: Load critical content first
3. **Code Splitting**: Split JavaScript bundles
4. **Image Lazy Loading**: Load images when in viewport

#### When to Use

- Large applications
- Mobile applications (bandwidth constraints)
- Improve initial page load time
- Reduce initial bundle size

---

# Part IX — Reliability (HA & DR)

## High Availability (HA) Patterns

```mermaid
graph TB
    subgraph ActiveActive["Active-Active"]
        GTM[Global Traffic Manager]
        R1[Region 1 - Active]
        R2[Region 2 - Active]
        GTM --> R1
        GTM --> R2
    end
    subgraph ActivePassive["Active-Passive"]
        LB[Load Balancer]
        Active[Active]
        Passive[Standby]
        LB --> Active
        LB -.failover.-> Passive
    end
```

### Active-Active HA

#### Principles

1. **Both Instances Serve Traffic**: Two or more instances/clusters process traffic simultaneously
2. **Global Traffic Manager**: Distributes traffic (e.g., Azure Front Door, AWS Route 53, Cloudflare)
3. **Stateless Applications**: Works best when application is stateless; state in DB/cache
4. **No Single Point of Failure**: If one instance fails, others continue serving

#### Characteristics

- Both clusters/instances process traffic concurrently
- Users typically don't notice disruption when one instance fails
- Best for load-balanced, stateless services
- Requires supporting tech (DB, cache) also deployed across regions

#### When to Use

- Stateless applications
- Need 99.99%+ uptime
- Can afford running full capacity in multiple regions
- Global user base (low latency to nearest region)

#### Cloud Examples

- **AKS**: Two identical AKS clusters in paired regions + global load balancer
- **AWS**: Multi-region ALB + EKS in each region
- **GCP**: Global Load Balancing + GKE in multiple regions

---

### Active-Passive HA

#### Principles

1. **Active Instance Serves Traffic**: One instance processes traffic
2. **Passive Standby**: Redundant instance on standby, brought online on failure
3. **Virtual IP (VIP) or DNS**: Failover with minimal reconfiguration
4. **Monitoring**: Pacemaker, health checks, or cloud load balancer triggers failover

#### Characteristics

- One instance processes traffic; others remain standby
- More cost-effective when DB/resources active in only one region
- Failover typically 1–2 minutes for 99.99% uptime targets
- Standby can be scaled down (e.g., smaller instance) to save cost

#### When to Use

- Stateful applications or single-region database
- Cost-sensitive; cannot run full active-active
- Acceptable 1–2 minute failover window
- Regulatory or data residency limits

---

### Multi-AZ (Single Region) HA

#### Principles

1. **Multiple Availability Zones**: Deploy across AZs within one region
2. **Synchronous Replication**: DB replication across AZs (e.g., RDS Multi-AZ)
3. **Load Balancer**: Distributes across AZs; auto-failover on AZ failure
4. **No Cross-Region**: Protects against AZ failure, not region-wide disaster

#### When to Use

- Protect against datacenter-level failure (power, flood, network)
- Don't need multi-region (cost, complexity)
- Standard for production workloads in cloud

---

### Session Affinity & State Management for HA

#### Principles

1. **Stateless Preferred**: Store session in Redis/ElastiCache or DB; any instance can serve
2. **Sticky Sessions**: If required, use load balancer sticky sessions (cookie or IP)
3. **Replication**: Session store replicated across AZs/regions for HA
4. **Health Checks**: Remove unhealthy instances from pool

#### When to Use

- Need HA without losing user session
- Prefer stateless + external session store over sticky sessions

---

## Disaster Recovery (DR) Patterns

```mermaid
graph TB
    subgraph Strategies["DR Strategies"]
        Backup[Backup & Restore<br/>RTO: hours]
        Pilot[Pilot Light<br/>RTO: ~1h]
        Warm[Warm Standby<br/>RTO: minutes]
        Active[Multi-Site Active<br/>RTO: near zero]
    end
    Cost[Cost] --> Backup
    Cost --> Pilot
    Cost --> Warm
    Cost --> Active
    Backup --> Cost
    Active --> Cost
```

### RTO and RPO

- **RTO (Recovery Time Objective)**: Maximum acceptable time from outage to service restoration (downtime).
- **RPO (Recovery Point Objective)**: Maximum acceptable time since last recovery point (data loss).
- Lower RTO/RPO = less downtime and data loss but higher cost and complexity.

---

### Backup and Restore

#### Principles

1. **Backup Data**: Regular backups to another region (e.g., S3 cross-region replication, DB snapshots)
2. **IaC for Restore**: Infrastructure and app redeployed in DR region via Terraform/CloudFormation
3. **No Standby Infrastructure**: DR region has no running workload until disaster
4. **Recovery**: Restore data, deploy infra, deploy app, switch DNS

#### Typical RTO/RPO

- RTO: hours (4–24+)
- RPO: hours (backup frequency)

#### When to Use

- Cost-sensitive
- Can tolerate hours of downtime and data loss
- Non-critical or batch workloads
- Good for data loss/corruption mitigation

---

### Pilot Light

#### Principles

1. **Minimal Core Running in DR**: Only essential components run in recovery region (e.g., DB replica, small app instance)
2. **Data Replicated Continuously**: DB replication (e.g., RDS cross-region replica, DynamoDB global tables)
3. **Scale-Up on Failover**: On disaster, scale up app tier, add load balancer, switch DNS
4. **Infrastructure Pre-Provisioned**: VPC, subnets, routing, load balancing defined; scale from minimal to full

#### Typical RTO/RPO

- RTO: tens of minutes to ~1 hour
- RPO: minutes (replication lag)

#### When to Use

- Balance of cost and recovery time
- Don't need active-active
- Willing to scale up at failover time

---

### Warm Standby

#### Principles

1. **Scaled-Down Full Environment**: DR region runs a scaled-down copy of full stack (e.g., smaller instance sizes, fewer replicas)
2. **Continuous Data Replication**: Async replication to DR (e.g., RDS read replica, DynamoDB streams)
3. **Always-On Workload**: Application and DB run 24/7 at reduced capacity
4. **Scale-Up on Failover**: Increase instance size/count and switch traffic

#### Typical RTO/RPO

- RTO: minutes to ~30 minutes
- RPO: minutes (replication lag)

#### When to Use

- Need faster recovery than pilot light
- Can afford always-on scaled-down DR
- Critical business systems

---

### Multi-Site Active-Active (Hot Standby)

#### Principles

1. **All Sites Serve Traffic**: Multiple regions active simultaneously
2. **Global Load Balancer**: Route 53, Front Door, Cloudflare for health-based routing
3. **Data Replication**: Multi-master or active-active DB (e.g., DynamoDB global tables, Aurora global DB)
4. **Zero Planned Downtime**: Failover is traffic shift; no scale-up step

#### Typical RTO/RPO

- RTO: near zero (traffic shift)
- RPO: seconds to minutes (replication)

#### When to Use

- Mission-critical, global systems
- Need minimal RTO and RPO
- Can afford full capacity in multiple regions

#### Design Considerations

- Data consistency (eventual vs strong)
- Conflict resolution in multi-master
- DNS/routing and failback strategy
- Encrypt in transit (TLS 1.2+) and at rest; secure keys

---

### DR Testing and Runbooks

- **Regular DR Drills**: Quarterly or semi-annual failover tests
- **Runbooks**: Step-by-step failover and failback procedures
- **Automation**: Prefer automated failover where possible (e.g., RDS Multi-AZ)
- **Failback**: Plan to return to primary region after remediation

---

# Part X — Networking

## Cloud Network Patterns

```mermaid
graph TB
    subgraph VPC["VPC"]
        subgraph Public["Public Subnets"]
            ALB[Load Balancer]
            NAT[NAT Gateway]
        end
        subgraph Private["Private Subnets"]
            App[Application]
            DB[(Database)]
        end
    end
    Internet --> ALB
    ALB --> App
    App --> DB
    App --> NAT
    NAT --> Internet
```

### VPC / Virtual Network (Single Tenant)

#### Principles

1. **Isolated Network**: Private IP space (e.g., 10.0.0.0/16), subnets (public/private)
2. **Public Subnets**: For load balancers, NAT gateways; optional direct internet
3. **Private Subnets**: Application and data tiers; outbound via NAT
4. **Security Groups / NSGs**: Stateful firewall at instance/NIC level

#### When to Use

- Default for any workload in AWS, Azure, GCP
- Single account/project or single application boundary

---

### VPC Peering (Direct Connect)

#### Principles

1. **Direct Link**: Two VPCs (or VNets) connected without gateway
2. **No Transitive Routing**: A↔B and B↔C does not imply A↔C
3. **Limits**: e.g., 125 peering connections per VPC (AWS); regional or global depending on provider
4. **Low Latency**: Direct path between VPCs

#### When to Use

- Few VPCs (e.g., 2–5)
- Simple connectivity
- No need for transitive routing or central inspection

---

### Hub-and-Spoke (Transit Gateway / Virtual WAN)

#### Principles

1. **Hub VPC/VNet**: Central network with shared services (firewall, VPN/ExpressRoute, DNS)
2. **Spoke VPCs/VNets**: Workloads; connect only to hub (no spoke-to-spoke by default)
3. **Transit Gateway (AWS) / Virtual WAN (Azure)**: Managed hub; scales to thousands of attachments
4. **Segmentation**: Route tables per spoke or per group for isolation

#### AWS

- **Transit Gateway**: Up to 5,000 attachments per region, high bandwidth; route tables for segmentation
- **Transit VPC** (legacy): Hub VPC with EC2 VPN appliances; more ops overhead

#### Azure

- **Hub-and-Spoke**: VNet peering from spokes to hub; hub has Azure Firewall, VPN Gateway, ExpressRoute
- **Virtual WAN**: Managed global backbone; multiple VNets and on-prem sites

#### When to Use

- Many VPCs/VNets
- Centralized security (inspection, egress)
- Hybrid (on-prem + cloud)
- Need transitive routing

---

### PrivateLink / Private Endpoints

#### Principles

1. **Private Connectivity**: Access AWS/Azure services (e.g., S3, DynamoDB, storage) over private IP inside VPC
2. **No Public Internet**: Traffic stays on provider backbone
3. **No VPC Peering**: Consumer VPC does not peer with service provider
4. **DNS**: Private DNS zone so hostname resolves to private IP

#### When to Use

- Compliance (no public internet for data)
- Reduce exposure
- Access SaaS or partner services privately

---

### Hybrid Cloud Connectivity (Cloud Side)

#### VPN (Site-to-Site / Point-to-Site)

- **Site-to-Site**: On-prem network ↔ VPC/VNet over encrypted VPN (IPsec)
- **Point-to-Site**: Individual users/clients to VNet
- **Throughput**: Typically up to ~100 Mbps per tunnel; cost-effective for small/medium bandwidth
- **Use**: Low cost, moderate bandwidth, simple setup

#### Dedicated Connection (AWS Direct Connect / Azure ExpressRoute)

- **Private Link**: Dedicated circuit from on-prem to cloud
- **Higher Throughput**: 1–100 Gbps
- **Lower Latency, More Predictable**: No internet path
- **Use**: Production, high bandwidth, compliance

#### SD-WAN with Cloud

- **Overlay**: SD-WAN over existing links (MPLS, internet, LTE)
- **Integration**: With Azure Virtual WAN or AWS Transit Gateway for optimized path selection
- **Use**: Multiple branches, hybrid, replace/augment MPLS

---

## On-Premises Network Patterns

```mermaid
graph TB
    Internet[Internet]
    FW1[Firewall]
    DMZ[DMZ<br/>Web, VPN]
    FW2[Internal Firewall]
    LAN[Internal LAN<br/>App, DB]
    Internet --> FW1
    FW1 --> DMZ
    DMZ --> FW2
    FW2 --> LAN
```

### DMZ (Perimeter Network)

#### Principles

1. **Buffer Zone**: Network segment between untrusted (internet) and trusted (internal LAN)
2. **Public-Facing Services**: Web servers, proxy, VPN gateways in DMZ
3. **Firewall Rules**: Inbound: internet → DMZ only; DMZ → internal only as needed; outbound: policy-based
4. **No Direct Internet to LAN**: All internet traffic via DMZ and firewall

#### When to Use

- Traditional perimeter security
- Public web/app servers
- Before moving to zero-trust (can coexist during transition)

---

### Network Segmentation (VLANs / Subnets)

#### Principles

1. **Segment by Function**: e.g., user LAN, server LAN, management, IoT
2. **VLANs / Subnets**: Separate broadcast domains; route between segments via firewall/router
3. **Access Control**: Allow only required flows between segments (e.g., app tier → DB tier only)
4. **Blast Radius**: Limit lateral movement after compromise

#### When to Use

- Any on-prem datacenter
- Compliance (e.g., PCI: cardholder data segment)
- Reduce lateral movement

---

### Zero-Trust On-Prem (Microsegmentation)

#### Principles

1. **Verify Explicitly**: Authenticate and authorize every flow (identity, device, context)
2. **Least Privilege**: Just-in-time / just-enough-access; no default trust by segment
3. **Assume Breach**: Minimize blast radius with granular policy (host, app, DB, not just network)
4. **Dynamic Policy**: Use identity and context (not only IP/VLAN) for allow/deny

#### Implementation

- **Identity**: Integrate with IdP (e.g., Azure AD, Okta); conditional access
- **Device**: Device compliance and health
- **Microsegmentation**: Host firewall or SDN (e.g., VMware NSX, Cisco ACI, cloud-native controls)
- **Incremental**: Start with high-value assets; expand over time

#### When to Use

- High-security or regulated environments
- Modernizing from pure perimeter/DMZ
- Align with zero-trust frameworks (CISA, NSA, NIST)

---

### Hybrid On-Prem to Cloud

#### Patterns

1. **VPN or ExpressRoute/Direct Connect**: From on-prem edge to cloud hub (VNet/Transit Gateway)
2. **SD-WAN**: Branch sites + HQ + cloud hub; central policy, path selection
3. **Extended VLAN (L2 Extension)**: Stretch VLAN to cloud (e.g., L2 VPN, EVPN); use sparingly (complexity, broadcast)
4. **Identity and DNS**: Federate identity (SSO); consistent DNS (e.g., Route 53 Resolver, Azure DNS Private Resolver)

#### When to Use

- Migration (lift-and-shift, hybrid during transition)
- Legacy apps that must stay on-prem
- Data residency with cloud burst or DR in cloud

---

### On-Prem High Availability

- **Redundant Links**: Multiple paths to core and to cloud (dual VPN, dual ExpressRoute)
- **Active-Passive or Active-Active**: Firewalls and routers; state sync where needed
- **Monitoring**: NMS, flow logs, health checks for automatic failover
- **Documentation**: Runbooks for link/device failure and DR

---

# Reference

## Reference Examples

```mermaid
graph LR
    subgraph Build["05-build/"]
        Domain[domain/entities]
        UseCase[application/use-cases]
        Ports[application/ports]
        TF[terraform/]
        K8s[kubernetes/]
        Docker[Dockerfile]
    end
    Domain --> UseCase
    UseCase --> Ports
    TF --> K8s
    K8s --> Docker
```

- Domain entities: `05-build/application/src/domain/entities/Document.ts`
- Use cases: `05-build/application/src/application/use-cases/UploadDocumentUseCase.ts`
- Ports: `05-build/application/src/application/ports/UploadPort.ts`
- Terraform: `05-build/terraform/main.tf`
- Kubernetes: `05-build/kubernetes/deployment.yaml`
- Dockerfile: `05-build/docker/Dockerfile.document-upload`
