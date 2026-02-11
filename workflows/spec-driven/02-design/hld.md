# High-Level Design (HLD)
## Secure Document Management API

**Version:** 1.0  
**Date:** 2026-02-09  
**Status:** Design Phase  
**Traceability:** ASRs `01-ingest/asrs-extracted.md` (F-ASR-001..004, NF-ASR-001..005)

---

## 1. System Overview

The Secure Document Management API is a cloud-native, microservices-based system that provides secure document storage, retrieval, and management capabilities. The architecture follows Hexagonal Architecture (ADR-002), implements zero-trust security, and ensures compliance with NIS2 and ISO27001 standards.

### Key Characteristics
- **Architecture Pattern:** Hexagonal Architecture (Ports & Adapters)
- **Deployment Model:** Microservices on Kubernetes (ADR-001)
- **Security Model:** Zero-trust with mTLS
- **Communication:** Event-driven with synchronous REST APIs
- **Scalability:** Horizontal auto-scaling
- **C4 Model:** Context → Container → Component (see [c4-model.md](../../../docs/explanation/c4-model.md))

---

## 2. C4 Level 1 — System Context

*One diagram: system and external actors.*

```mermaid
graph TB
    subgraph "External"
        User[User]
        Web[Web Application]
        Mobile[Mobile App]
        API_Client[API Clients]
    end

    System["Secure Document Management API<br/>(Software System)"]

    User --> Web
    User --> Mobile
    Web --> System
    Mobile --> System
    API_Client --> System
```

---

## 3. C4 Level 2 — Container Diagram

*Deployable units: services and data stores.*

```mermaid
graph TB
    subgraph "Client Layer"
        Web[Web Application]
        Mobile[Mobile App]
        API_Client[API Clients]
    end

    subgraph "API Gateway Layer"
        Gateway[API Gateway<br/>Kong/NGINX<br/>Rate Limiting, SSL Termination]
    end

    subgraph "Application Services Layer"
        Auth[Identity & Access Service<br/>JWT, RBAC, OAuth2]
        Upload[Document Upload Service<br/>Validation, Virus Scan]
        Storage[Document Storage Service<br/>S3 Operations, Versioning]
        Search[Search Service<br/>Metadata & Full-Text Search]
        Audit[Audit Service<br/>Event Logging, Compliance]
    end

    subgraph "Data Layer"
        AuthDB[(Auth Database<br/>PostgreSQL RDS)]
        MetaDB[(Metadata Database<br/>PostgreSQL RDS)]
        SearchIdx[(Search Index<br/>OpenSearch)]
        ObjectStore[(Object Storage<br/>S3)]
        Cache[(Cache<br/>Redis ElastiCache)]
    end

    subgraph "Infrastructure Services"
        KMS[Key Management<br/>AWS KMS]
        Queue[Message Queue<br/>Amazon SQS/SNS]
        Monitor[Monitoring<br/>Prometheus, Grafana]
        Logs[Logging<br/>CloudWatch/ELK]
    end

    Web --> Gateway
    Mobile --> Gateway
    API_Client --> Gateway

    Gateway -.mTLS.-> Auth
    Gateway -.mTLS.-> Upload
    Gateway -.mTLS.-> Storage
    Gateway -.mTLS.-> Search

    Auth --> AuthDB
    Auth --> Cache
    Upload --> ObjectStore
    Upload --> Queue
    Storage --> ObjectStore
    Storage --> MetaDB
    Storage --> KMS
    Search --> SearchIdx
    Search --> MetaDB

    Upload --> Audit
    Storage --> Audit
    Search --> Audit

    Audit --> Logs
    All[All Services] --> Monitor

    style Gateway fill:#e1f5ff
    style Auth fill:#fff4e1
    style Upload fill:#fff4e1
    style Storage fill:#fff4e1
    style Search fill:#fff4e1
    style Audit fill:#fff4e1
```

---

## 4. C4 Level 3 — Component Architecture (Hexagonal)

### 4.1 Document Upload Service

```mermaid
graph LR
    subgraph "Hexagonal Architecture"
        subgraph "Application Core"
            Domain[Domain Logic<br/>Upload Rules, Validation]
            Ports[Ports<br/>Upload Port, Storage Port]
        end
        
        subgraph "Adapters - Inbound"
            REST[REST API Adapter]
            Event[Event Listener Adapter]
        end
        
        subgraph "Adapters - Outbound"
            S3[S3 Adapter]
            VirusScan[Virus Scanner Adapter]
            Queue[Message Queue Adapter]
            Audit[Audit Adapter]
        end
    end

    REST --> Ports
    Event --> Ports
    Ports --> Domain
    Domain --> Ports
    Ports --> S3
    Ports --> VirusScan
    Ports --> Queue
    Ports --> Audit
```

**Responsibilities:**
- Accept file uploads via REST API
- Validate file type, size, format
- Integrate with virus scanning service
- Store files in S3 with encryption
- Publish upload events to message queue
- Log audit events

**Technology:** Node.js/Express or Java/Spring Boot

---

### 4.2 Document Storage Service

```mermaid
graph TB
    subgraph "Storage Service"
        API[Storage API]
        Version[Version Manager]
        Encrypt[Encryption Handler]
        Replicate[Replication Handler]
    end

    API --> Version
    Version --> Encrypt
    Encrypt --> S3[(S3 Bucket)]
    Encrypt --> KMS[KMS Keys]
    Version --> Replicate
    Replicate --> Backup[(Backup S3)]
```

**Responsibilities:**
- Store documents in S3 with versioning
- Manage encryption keys via KMS
- Handle document versioning
- Replicate to backup storage
- Provide document metadata

**Technology:** Node.js/Express or Java/Spring Boot

---

### 4.3 Search Service

```mermaid
graph LR
    subgraph "Search Service"
        SearchAPI[Search API]
        MetaSearch[Metadata Search]
        FullText[Full-Text Search]
        Indexer[Index Manager]
    end

    SearchAPI --> MetaSearch
    SearchAPI --> FullText
    MetaSearch --> PG[(PostgreSQL)]
    FullText --> ES[(OpenSearch)]
    Indexer --> ES
    Queue[Event Queue] --> Indexer
```

**Responsibilities:**
- Provide metadata search (PostgreSQL)
- Provide full-text search (OpenSearch)
- Index documents on upload/update
- Handle search queries with pagination
- Cache frequent queries

**Technology:** Node.js/Express or Java/Spring Boot

---

## 5. Dynamic Diagrams (Sequence)

### 5.1 Document Upload Flow

```mermaid
sequenceDiagram
    participant Client
    participant Gateway
    participant Auth
    participant Upload
    participant VirusScan
    participant S3
    participant Queue
    participant Audit

    Client->>Gateway: POST /api/v1/documents (file + token)
    Gateway->>Auth: Validate JWT token
    Auth-->>Gateway: Token valid, user permissions
    Gateway->>Upload: Forward upload request
    Upload->>Upload: Validate file (type, size)
    Upload->>VirusScan: Scan file
    VirusScan-->>Upload: Scan result (clean/infected)
    alt File is clean
        Upload->>S3: Store encrypted file
        S3-->>Upload: File stored, version ID
        Upload->>Queue: Publish upload event
        Upload->>Audit: Log upload event
        Upload-->>Gateway: 201 Created (document ID)
        Gateway-->>Client: 201 Created
    else File is infected
        Upload->>Audit: Log rejected upload
        Upload-->>Gateway: 400 Bad Request
        Gateway-->>Client: 400 Bad Request
    end
```

### 5.2 Document Search Flow

```mermaid
sequenceDiagram
    participant Client
    participant Gateway
    participant Auth
    participant Search
    participant Cache
    participant PG[(PostgreSQL)]
    participant ES[(OpenSearch)]

    Client->>Gateway: GET /api/v1/documents?q=keyword
    Gateway->>Auth: Validate JWT token
    Auth-->>Gateway: Token valid
    Gateway->>Search: Forward search request
    Search->>Cache: Check cache
    alt Cache hit
        Cache-->>Search: Cached results
        Search-->>Gateway: 200 OK (results)
    else Cache miss
        Search->>PG: Query metadata
        Search->>ES: Full-text search
        PG-->>Search: Metadata results
        ES-->>Search: Full-text results
        Search->>Search: Merge & rank results
        Search->>Cache: Store in cache
        Search-->>Gateway: 200 OK (results)
    end
    Gateway-->>Client: 200 OK
```

### 5.3 Authentication Flow

```mermaid
sequenceDiagram
    participant Client
    participant Gateway
    participant Auth
    participant DB[(Auth DB)]
    participant Cache[(Redis)]

    Client->>Gateway: POST /api/v1/auth/login (credentials)
    Gateway->>Auth: Forward login request
    Auth->>DB: Validate credentials
    DB-->>Auth: User data
    alt Valid credentials
        Auth->>Auth: Generate JWT token
        Auth->>Cache: Store session (TTL)
        Auth-->>Gateway: 200 OK (JWT token)
        Gateway-->>Client: 200 OK (JWT token)
    else Invalid credentials
        Auth-->>Gateway: 401 Unauthorized
        Gateway-->>Client: 401 Unauthorized
    end
```

---

## 6. Deployment Architecture

```mermaid
graph TB
    subgraph "AWS Cloud"
        subgraph "VPC - Public Subnets"
            ALB[Application Load Balancer]
            NAT[NAT Gateway]
        end
        
        subgraph "VPC - Private Subnets (AZ-1)"
            EKS1[EKS Cluster Node Group 1]
            Pod1[API Gateway Pods]
            Pod2[Service Pods]
        end
        
        subgraph "VPC - Private Subnets (AZ-2)"
            EKS2[EKS Cluster Node Group 2]
            Pod3[API Gateway Pods]
            Pod4[Service Pods]
        end
        
        subgraph "Data Layer"
            RDS1[(RDS Primary<br/>PostgreSQL)]
            RDS2[(RDS Replica<br/>PostgreSQL)]
            ES1[(OpenSearch<br/>Cluster)]
            Redis1[(ElastiCache<br/>Redis)]
            S3[(S3 Buckets)]
        end
        
        subgraph "Managed Services"
            KMS1[AWS KMS]
            SQS1[Amazon SQS]
            CloudWatch1[CloudWatch]
        end
    end

    Internet --> ALB
    ALB --> Pod1
    ALB --> Pod3
    Pod1 --> Pod2
    Pod3 --> Pod4
    Pod2 --> RDS1
    Pod4 --> RDS1
    RDS1 --> RDS2
    Pod2 --> ES1
    Pod2 --> Redis1
    Pod2 --> S3
    Pod2 --> KMS1
    Pod2 --> SQS1
    Pod2 --> CloudWatch1
```

---

## 7. Security Architecture

### 6.1 Zero-Trust Network

```mermaid
graph TB
    subgraph "Zero-Trust Zones"
        Zone1[Internet Zone<br/>Public]
        Zone2[DMZ Zone<br/>API Gateway]
        Zone3[Application Zone<br/>Microservices]
        Zone4[Data Zone<br/>Databases]
    end

    Zone1 -.TLS 1.3.-> Zone2
    Zone2 -.mTLS.-> Zone3
    Zone3 -.mTLS.-> Zone4

    Zone2 --> Policy1[Network Policies]
    Zone3 --> Policy2[Service Mesh Policies]
    Zone4 --> Policy3[Database Firewall]
```

**Security Controls:**
- **Network Segmentation:** VPC with public/private subnets
- **Service Mesh:** Istio/Linkerd for mTLS between services
- **Network Policies:** Kubernetes NetworkPolicies
- **Security Groups:** AWS Security Groups with least privilege
- **WAF:** Web Application Firewall at API Gateway

### 6.2 Encryption Architecture

```mermaid
graph LR
    Client[Client] --> TLS1[TLS 1.3<br/>In Transit]
    TLS1 --> Gateway[API Gateway]
    Gateway --> mTLS1[mTLS<br/>Service Mesh]
    mTLS1 --> Service[Microservice]
    Service --> AES[AES-256<br/>At Rest]
    AES --> S3[(S3 Encrypted)]
    Service --> KMS[KMS<br/>Key Management]
```

**Encryption:**
- **In Transit:** TLS 1.3 for client-to-gateway, mTLS for inter-service
- **At Rest:** AES-256 encryption for S3, database encryption
- **Key Management:** AWS KMS for key rotation and management

---

## 8. Technology Stack

### Application Layer
- **API Gateway:** Kong or AWS API Gateway
- **Services:** Node.js/Express or Java/Spring Boot
- **Service Mesh:** Istio or Linkerd
- **Container Runtime:** Docker
- **Orchestration:** Kubernetes (EKS)

### Data Layer
- **Primary Database:** PostgreSQL (RDS)
- **Search Engine:** OpenSearch (managed)
- **Cache:** Redis (ElastiCache)
- **Object Storage:** Amazon S3
- **Message Queue:** Amazon SQS/SNS

### Infrastructure
- **Infrastructure as Code:** Terraform
- **CI/CD:** GitHub Actions
- **Monitoring:** Prometheus + Grafana
- **Logging:** CloudWatch Logs / ELK Stack
- **Tracing:** Jaeger or AWS X-Ray
- **Key Management:** AWS KMS

### Security
- **Certificate Management:** AWS Certificate Manager (ACM)
- **Secrets Management:** AWS Secrets Manager or HashiCorp Vault
- **Vulnerability Scanning:** Snyk, Trivy
- **Security Monitoring:** AWS GuardDuty, CloudTrail

---

## 9. Scalability Design

### Horizontal Scaling
- **Kubernetes HPA:** Auto-scale pods based on CPU/memory
- **KEDA:** Event-driven autoscaling for queue-based workloads
- **Database Read Replicas:** Scale read operations
- **CDN:** CloudFront for document delivery

### Caching Strategy
- **API Response Cache:** Redis for frequently accessed metadata
- **CDN Cache:** CloudFront for document delivery
- **Database Query Cache:** Application-level caching

### Load Balancing
- **Application Load Balancer:** AWS ALB for external traffic
- **Service Mesh Load Balancing:** Istio/Linkerd for inter-service

---

## 10. Observability

### Metrics (Prometheus)
- Request rate, latency, error rate per service
- Database connection pool metrics
- Cache hit/miss ratios
- Queue depth and processing time
- Resource utilization (CPU, memory, disk)

### Logging (CloudWatch/ELK)
- Structured JSON logs with correlation IDs
- Security events (authentication, authorization failures)
- Audit logs (document access, modifications)
- Error logs with stack traces

### Tracing (Jaeger/X-Ray)
- Distributed tracing across services
- Request flow visualization
- Performance bottleneck identification

### Alerting
- **Critical:** Service downtime, security breaches
- **Warning:** High error rates, performance degradation
- **Info:** Deployment events, scaling events

---

## 11. Disaster Recovery

### Backup Strategy
- **Database:** Automated daily backups, retained for 30 days
- **S3:** Versioning enabled, cross-region replication
- **Configuration:** Infrastructure state in Terraform Cloud

### Recovery Procedures
- **RTO (Recovery Time Objective):** < 4 hours
- **RPO (Recovery Point Objective):** < 1 hour
- **Failover:** Automated failover to secondary region
- **Testing:** Quarterly DR drills

---

## 12. API Design

### REST API Structure
```
/api/v1/
  /auth
    POST   /login
    POST   /logout
    POST   /refresh
  /documents
    POST   /documents          # Upload document
    GET    /documents          # List documents
    GET    /documents/{id}     # Get document metadata
    GET    /documents/{id}/download  # Download document
    PUT    /documents/{id}     # Update document metadata
    DELETE /documents/{id}     # Delete document
    GET    /documents/{id}/versions  # List versions
  /search
    GET    /search?q={query}   # Search documents
```

### API Versioning
- URL-based versioning: `/api/v1/`, `/api/v2/`
- Backward compatibility maintained for 1 year

---

## 13. Architecture Decision Records (ADRs)

See separate ADR documents:
- **ADR-001:** Microservices Architecture Pattern
- **ADR-002:** Hexagonal Architecture for Services
- **ADR-003:** PostgreSQL vs NoSQL Database Choice
- **ADR-004:** OpenSearch for Full-Text Search
- **ADR-005:** Istio Service Mesh Selection
- **ADR-006:** AWS EKS for Kubernetes Orchestration
- **ADR-007:** Kong API Gateway Selection

---

**Next Steps:**
1. Review HLD with stakeholders
2. Proceed to License Phase (Compliance Verification)
3. Generate detailed ADRs for key decisions
