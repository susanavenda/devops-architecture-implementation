# AI Architecture Generation Guide

What you can generate with AI (Cursor) for architecture, leveraging your Spec-Driven Architecture Factory.

**Default example:** Automation Platform 2025 — Silo protocol, DORA 2025, RHEL patch. See [README](../README.md) and [automation-platform/05-build/](../automation-platform/05-build/).

## 🎯 Core Architectural Artifacts

### 1. **High-Level Design (HLD) Documents**
- **Mermaid.js diagrams** (system architecture, sequence, component, deployment)
- **Architecture Decision Records (ADRs)** with rationale, alternatives, consequences
- **System context diagrams** (actors, systems, boundaries)
- **Container diagrams** (applications, data stores, infrastructure)
- **Component diagrams** (internal structure, dependencies)

**Example prompt:**
```
Generate an HLD for a microservices API gateway following Hexagonal Architecture.
Include: Mermaid system diagram, ADR for API gateway pattern choice, component breakdown.
```

### 2. **Architecture Diagrams (Mermaid)**
- **System Architecture** (`graph TB`, `graph LR`)
- **Sequence Diagrams** (`sequenceDiagram`)
- **Class/Component Diagrams** (`classDiagram`)
- **State Diagrams** (`stateDiagram-v2`)
- **Deployment Diagrams** (`graph`)
- **C4 Model** (Context, Container, Component, Code)

**Example prompt:**
```
Create a Mermaid sequence diagram for the authentication flow:
User → API Gateway → Auth Service → Database → Response
Include error handling and retry logic.
```

### 3. **Infrastructure as Code**
- **Terraform modules** (VPC, EKS, RDS, S3, networking)
- **Ansible playbooks** (deployment, configuration, updates)
- **Kubernetes manifests** (Deployments, Services, Ingress, ConfigMaps)
- **Dockerfiles** (multi-stage, security-hardened)
- **Helm charts** (Kubernetes package management)

**Example prompt:**
```
Generate Terraform for a secure API gateway:
- VPC with public/private subnets
- Application Load Balancer
- EKS cluster with node groups
- RDS PostgreSQL (encrypted)
- Security groups following zero-trust
```

### 4. **Security Architecture**
- **Threat models** (STRIDE, attack trees)
- **Security controls matrix** (NIS2, ISO27001 compliance)
- **mTLS configuration** (certificates, mutual authentication)
- **Zero-Trust network diagrams**
- **IAM policies** (AWS, Azure, GCP)
- **Security architecture diagrams**

**Example prompt:**
```
Design a zero-trust security architecture for the API gateway:
- mTLS between all services
- Service mesh (Istio/Linkerd)
- Network segmentation
- Compliance with NIS2 requirements
```

### 5. **Event-Driven Architecture**
- **Event flow diagrams** (Kafka, RabbitMQ, AWS EventBridge)
- **Event sourcing patterns**
- **CQRS implementations**
- **Saga patterns** (distributed transactions)
- **Event schema definitions** (Avro, JSON Schema)

**Example prompt:**
```
Design an event-driven architecture for order processing:
- Order Service publishes OrderCreated event
- Payment Service subscribes and processes payment
- Inventory Service reserves stock
- Use Saga pattern for distributed transaction
Include Mermaid sequence diagram.
```

### 6. **API Design**
- **OpenAPI/Swagger specifications**
- **REST API contracts**
- **GraphQL schemas**
- **gRPC proto files**
- **API gateway configurations** (Kong, AWS API Gateway, NGINX)

**Example prompt:**
```
Generate OpenAPI 3.0 spec for a user management API:
- POST /users (create)
- GET /users/{id} (read)
- PUT /users/{id} (update)
- DELETE /users/{id} (delete)
Include authentication, validation, error responses.
```

### 7. **Database Architecture**
- **Entity-Relationship Diagrams (ERD)** (Mermaid)
- **Database schema** (SQL DDL)
- **Data migration scripts**
- **Indexing strategies**
- **Partitioning/sharding plans**

**Example prompt:**
```
Design a PostgreSQL schema for an e-commerce platform:
- Users, Products, Orders, OrderItems tables
- Proper indexes, foreign keys, constraints
- Include ERD in Mermaid format
```

### 8. **CI/CD Pipeline Architecture**
- **GitHub Actions workflows** (reusable, parameterized)
- **Pipeline diagrams** (build, test, deploy stages)
- **Infrastructure provisioning workflows**
- **Security scanning integration**
- **Deployment strategies** (blue-green, canary, rolling)

**Example prompt:**
```
Generate a GitHub Actions workflow for a Java microservice:
- Build with Maven
- Run tests and coverage
- Security scanning (SAST, dependency check)
- Build Docker image
- Deploy to EKS with blue-green strategy
```

### 9. **Observability Architecture**
- **Monitoring dashboards** (Prometheus, Grafana)
- **Logging architecture** (ELK, Loki, CloudWatch)
- **Tracing setup** (Jaeger, Zipkin, OpenTelemetry)
- **Alerting rules** (Prometheus, PagerDuty)
- **SLO/SLI definitions**

**Example prompt:**
```
Design observability for a microservices platform:
- Prometheus metrics (latency, error rate, throughput)
- Distributed tracing with OpenTelemetry
- Centralized logging (ELK stack)
- Grafana dashboards
Include architecture diagram.
```

### 10. **Disaster Recovery & High Availability**
- **DR runbooks**
- **Backup strategies**
- **Multi-region architecture**
- **Failover procedures**
- **RTO/RPO definitions**

**Example prompt:**
```
Design disaster recovery for a critical API:
- RTO: 1 hour, RPO: 15 minutes
- Multi-region active-passive setup
- Automated failover
- Backup and restore procedures
```

## 🏭 Using Your Spec-Driven Factory

### Workflow: RFP → Architecture

1. **Ingest** (Input RFP/spec)
   ```
   Analyze this RFP and extract Architecturally Significant Requirements (ASRs):
   [paste RFP text]
   ```

2. **Design** (Generate HLD)
   ```
   Based on the ASRs, generate:
   - High-Level Design document
   - Mermaid architecture diagrams
   - Architecture Decision Records
   - Compliance checklist (NIS2, ISO27001)
   ```

3. **License** (Verify compliance)
   ```
   Verify the design against:
   - Hexagonal Architecture principles
   - Event-Driven patterns
   - mTLS and Zero-Trust requirements
   - NIS2 compliance checklist
   ```

4. **Build** (Generate implementation)
   ```
   Generate implementation scaffolding:
   - Terraform infrastructure
   - Application code structure
   - CI/CD pipelines
   - Docker/Kubernetes configs
   ```

## 📊 Diagram Types You Can Generate

### Mermaid Diagrams
- **Flowcharts** (`graph`, `flowchart`)
- **Sequence diagrams** (`sequenceDiagram`)
- **Class diagrams** (`classDiagram`)
- **State diagrams** (`stateDiagram-v2`)
- **Entity-relationship** (`erDiagram`)
- **Gantt charts** (`gantt`)
- **Git graphs** (`gitGraph`)
- **User journey** (`journey`)
- **Pie charts** (`pie`)

### Architecture-Specific
- **C4 Model** (Context, Container, Component, Code)
- **UML diagrams** (via Mermaid or PlantUML)
- **AWS/Azure/GCP architecture diagrams** (text-based or Mermaid)
- **Network topology diagrams**
- **Data flow diagrams**

## 🎨 Example Prompts

### Complete Architecture Generation
```
Generate a complete architecture for a secure payment gateway:

1. System architecture diagram (Mermaid)
2. Sequence diagram for payment flow
3. Infrastructure (Terraform for AWS)
4. API specification (OpenAPI)
5. Database schema (PostgreSQL)
6. Security controls (mTLS, encryption, IAM)
7. CI/CD pipeline (GitHub Actions)
8. Observability setup (Prometheus, Grafana)
9. ADR for key decisions
10. Compliance checklist (NIS2, PCI-DSS)
```

### Pattern-Based Generation
```
Apply SWIFT-compliant patterns to design a transaction gateway:
- Message filtering and validation
- Idempotency and duplicate detection
- Secure transport (mTLS)
- Reconciliation and traceability
- Event-driven architecture
Include Mermaid diagrams and implementation code.
```

### Compliance-First Generation
```
Design a NIS2-compliant API gateway:
- Zero-trust network architecture
- mTLS between all services
- Encryption at rest and in transit
- Audit logging
- Access controls (RBAC)
- Incident response procedures
Generate HLD, diagrams, and compliance checklist.
```

## 🔧 Integration with Your Toolkit

Your `devops-libs` provides:
- **Templates** → AI can customize these
- **Patterns** → AI can apply and document
- **Compliance checks** → AI can verify against
- **Workflows** → AI can generate project-specific versions

**Example:**
```
Generate a new microservice project using devops-libs templates:
- Use golden-pipeline.yml workflow
- Apply Hexagonal Architecture pattern
- Include Terraform modules from toolkit
- Follow NIS2 compliance guidelines
- Generate Mermaid HLD diagram
```

## 🚀 Advanced: Multi-Artifact Generation

Generate everything for a new project:

```
Create a complete project architecture:

INPUT: RFP for "Secure Document Management API"

OUTPUT:
1. HLD document (Markdown)
2. System architecture diagram (Mermaid)
3. API specification (OpenAPI)
4. Database schema (SQL + ERD)
5. Infrastructure code (Terraform)
6. Application structure (Hexagonal)
7. CI/CD pipeline (GitHub Actions)
8. Docker/Kubernetes configs
9. Security architecture (mTLS, zero-trust)
10. Observability setup (Prometheus, Grafana)
11. ADRs for key decisions
12. Compliance verification checklist
```

## 📝 Best Practices

1. **Start with requirements** → Extract ASRs first
2. **Use your patterns** → Reference `library/hld-standards.md`
3. **Verify compliance** → Check against `library/compliance.md`
4. **Generate iteratively** → Start with HLD, then refine
5. **Document decisions** → Always include ADRs
6. **Reuse templates** → Leverage `devops-libs` components

## 🎯 Quick Reference

| Artifact | Prompt Template |
|----------|----------------|
| **HLD** | "Generate HLD for [system] following Hexagonal Architecture" |
| **Diagram** | "Create Mermaid [diagram type] for [component/flow]" |
| **Infrastructure** | "Generate Terraform for [AWS/Azure/GCP] [component]" |
| **API** | "Design OpenAPI spec for [service] with [features]" |
| **Security** | "Design zero-trust architecture for [system]" |
| **Pipeline** | "Generate CI/CD workflow for [language] microservice" |
| **Database** | "Design PostgreSQL schema for [domain] with ERD" |
| **Observability** | "Set up monitoring for [system] with Prometheus/Grafana" |

---

**Your Factory Workflow:**
1. **Ingest** → Extract ASRs from RFP
2. **Design** → Generate HLD + diagrams
3. **License** → Verify compliance
4. **Build** → Generate implementation code
