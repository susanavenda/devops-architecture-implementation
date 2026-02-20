# How to Generate Architecture with AI (Cursor)

Practical guide on **HOW** to actually create architectural artifacts using Cursor AI.

**Default workflow example:** Automation Platform 2025 — RFP → ASRs → HLD → LLD → License → Build. See [README](../README.md).

## 🎯 The Process: How Cursor Creates Architecture

### Method 1: Direct Prompting (Chat)

**Step 1:** Open Cursor Chat (`Cmd+L` or `Ctrl+L`)

**Step 2:** Ask for what you want:

```
Create a Mermaid system architecture diagram for a microservices API gateway.
Include: API Gateway, Auth Service, User Service, Database.
Show connections and data flow.
```

**Step 3:** Cursor generates the code:

```mermaid
graph TB
    Client[Client] --> Gateway[API Gateway]
    Gateway --> Auth[Auth Service]
    Gateway --> User[User Service]
    Auth --> DB[(Database)]
    User --> DB
```

**Step 4:** Save it to a file:
- Cursor can create the file directly
- Or you copy-paste into your `.md` file

### Method 2: Composer Mode (Multi-file Generation)

**Step 1:** Open Composer (`Cmd+I` or `Ctrl+I`)

**Step 2:** Describe what you want:

```
Generate a complete microservice architecture:

1. Create docs/architecture/hld.md with Mermaid diagrams
2. Create docs/architecture/adr-001-api-gateway.md (ADR)
3. Create terraform/main.tf for AWS infrastructure
4. Create api/openapi.yaml for API specification
5. Create docker/Dockerfile for the service
6. Follow Hexagonal Architecture pattern
```

**Step 3:** Cursor generates all files at once

### Method 3: File-by-File (Iterative)

**Step 1:** Create empty file: `docs/architecture/hld.md`

**Step 2:** Select the file, open Chat, say:

```
Fill this file with a High-Level Design document for a payment gateway.
Include:
- System overview
- Mermaid architecture diagram
- Component breakdown
- Technology choices
- Security considerations
```

**Step 3:** Cursor writes the content directly into the file

## 📝 Concrete Examples

### Example 1: Generate Mermaid Diagram

**You say:**
```
Create a Mermaid sequence diagram showing the authentication flow:
1. User sends credentials to API Gateway
2. Gateway forwards to Auth Service
3. Auth Service validates against Database
4. Auth Service returns JWT token
5. Gateway returns token to User
Include error handling if validation fails.
```

**Cursor creates:**
```markdown
# Authentication Flow

```mermaid
sequenceDiagram
    participant U as User
    participant G as API Gateway
    participant A as Auth Service
    participant D as Database

    U->>G: POST /login (credentials)
    G->>A: Validate credentials
    A->>D: Query user
    D-->>A: User data
    alt Valid credentials
        A->>A: Generate JWT
        A-->>G: JWT token
        G-->>U: 200 OK + token
    else Invalid credentials
        A-->>G: 401 Unauthorized
        G-->>U: 401 Unauthorized
    end
```
```

### Example 2: Generate Terraform Infrastructure

**You say:**
```
Generate Terraform code for a secure API gateway on AWS:
- VPC with public and private subnets across 2 AZs
- Application Load Balancer in public subnets
- EKS cluster in private subnets
- RDS PostgreSQL in private subnet
- Security groups allowing only necessary traffic
- Use variables for configuration
```

**Cursor creates:**
```hcl
# terraform/main.tf
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  default     = "10.0.0.0/16"
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "api-gateway-vpc"
  }
}

# ... (full Terraform code)
```

### Example 3: Generate Complete HLD Document

**You say:**
```
Create a High-Level Design document for a document management API.

Structure:
1. Title: "Document Management API - HLD"
2. System Overview section
3. Architecture Diagram (Mermaid)
4. Component Description
5. Technology Stack
6. Security Architecture
7. Deployment Architecture

Follow Hexagonal Architecture pattern.
Include mTLS and zero-trust security.
```

**Cursor creates:** A complete `docs/hld.md` file with all sections

### Example 4: Generate OpenAPI Specification

**You say:**
```
Generate an OpenAPI 3.0 specification for a user management API:

Endpoints:
- POST /users (create user)
- GET /users/{id} (get user)
- PUT /users/{id} (update user)
- DELETE /users/{id} (delete user)
- GET /users (list users with pagination)

Include:
- Request/response schemas
- Authentication (Bearer JWT)
- Error responses (400, 401, 404, 500)
- Validation rules
```

**Cursor creates:** Complete `api/openapi.yaml` file

## 🔄 Your Spec-Driven Factory Workflow

### Step 1: Ingest (Extract Requirements)

**You say:**
```
Analyze this RFP and extract Architecturally Significant Requirements (ASRs):

[paste RFP text]

Output:
- Functional requirements
- Non-functional requirements (performance, security, scalability)
- Constraints
- Assumptions
```

**Cursor creates:** `docs/asrs.md` with extracted requirements

### Step 2: Design (Generate Architecture)

**You say:**
```
Based on the ASRs in docs/asrs.md, generate:

1. High-Level Design document (docs/hld.md)
   - System architecture diagram (Mermaid)
   - Component breakdown
   - Technology choices

2. Architecture Decision Records (docs/adr/)
   - ADR-001: API Gateway pattern choice
   - ADR-002: Database selection
   - ADR-003: Authentication strategy

3. Reference library/hld-standards.md for patterns
4. Ensure compliance with library/compliance.md (NIS2, ISO27001)
```

**Cursor creates:** All design documents

### Step 3: License (Verify Compliance)

**You say:**
```
Verify the architecture in docs/hld.md against:

1. Hexagonal Architecture principles (library/hld-standards.md)
2. NIS2 compliance checklist (library/compliance.md)
3. ISO27001 requirements (library/compliance.md)
4. Security patterns (library/swift-patterns.md)

Flag any gaps or violations.
Generate a compliance report.
```

**Cursor creates:** `docs/compliance-report.md`

### Step 4: Build (Generate Implementation)

**You say:**
```
Generate implementation scaffolding based on docs/hld.md:

1. Terraform infrastructure (terraform/)
2. Application structure following Hexagonal Architecture (src/)
3. API specification (api/openapi.yaml)
4. Docker configuration (Dockerfile, docker-compose.yml)
5. Kubernetes manifests (k8s/)
6. CI/CD pipeline (.github/workflows/ci.yml)
7. Use templates from devops-libs where applicable
```

**Cursor creates:** All implementation files

## 🛠️ Practical Commands

### Generate Single Artifact

```
Create a Mermaid sequence diagram for [specific flow]
```

```
Generate Terraform code for [AWS component]
```

```
Write an ADR for [decision topic]
```

### Generate Multiple Files

```
Create a complete architecture package:
- docs/hld.md (with Mermaid diagrams)
- terraform/main.tf (infrastructure)
- api/openapi.yaml (API spec)
- docker/Dockerfile
- k8s/deployment.yaml
```

### Generate with Constraints

```
Design a zero-trust API gateway architecture:
- Must use mTLS between all services
- Must comply with NIS2 requirements
- Must follow Hexagonal Architecture pattern
- Must include observability (Prometheus, Grafana)
- Generate HLD, diagrams, and Terraform code
```

## 🎨 Advanced: Context-Aware Generation

### Using Your Existing Patterns

**You say:**
```
Generate an API gateway architecture using patterns from library/swift-patterns.md:
- Message filtering and validation
- Idempotency and duplicate detection
- Secure transport (mTLS)
- Event-driven architecture
- Reconciliation and traceability

Reference library/hld-standards.md for Hexagonal Architecture.
Ensure compliance with library/compliance.md.
```

**Cursor:** Reads your library files and applies patterns

### Reusing Your Toolkit

**You say:**
```
Create a new microservice project:

1. Use devops-libs/.github/workflows/golden-pipeline.yml
2. Apply Terraform modules from devops-libs/terraform/modules/
3. Use Docker templates from devops-libs/docker/
4. Follow conventions from devops-libs/.github/CONVENTIONS.md
5. Generate project structure with all configs
```

**Cursor:** References your toolkit and generates project

## 💡 Pro Tips

### 1. Be Specific
❌ "Create architecture"
✅ "Create a Mermaid system architecture diagram for a microservices payment gateway with API Gateway, Auth Service, Payment Service, and Database"

### 2. Provide Context
```
Given this RFP: [paste text]
Generate HLD following Hexagonal Architecture pattern.
Reference library/hld-standards.md for standards.
```

### 3. Iterate
```
1. First: "Create a basic system architecture diagram"
2. Then: "Add security components (mTLS, WAF)"
3. Then: "Add observability (Prometheus, Grafana)"
4. Then: "Generate Terraform code for this architecture"
```

### 4. Use Composer for Multi-File
```
Generate complete project structure:
- docs/architecture/hld.md
- terraform/main.tf
- src/ (application code)
- .github/workflows/ci.yml
- docker/Dockerfile
```

### 5. Reference Existing Files
```
Based on docs/asrs.md, generate architecture.
Follow patterns from library/hld-standards.md.
Ensure compliance with library/compliance.md.
```

## 🚀 Quick Start Examples

### Example: Generate Everything for a New Service

**Composer Prompt (`Cmd+I`):**
```
Create a complete microservice architecture for "User Management Service":

1. docs/architecture/
   - hld.md (High-Level Design with Mermaid diagrams)
   - adr-001-hexagonal-architecture.md
   - adr-002-database-choice.md
   - security-architecture.md

2. terraform/
   - main.tf (VPC, EKS, RDS)
   - variables.tf
   - outputs.tf

3. api/
   - openapi.yaml (REST API specification)

4. src/
   - Application structure following Hexagonal Architecture
   - Domain, Application, Infrastructure layers

5. docker/
   - Dockerfile (multi-stage, security-hardened)

6. k8s/
   - deployment.yaml
   - service.yaml
   - ingress.yaml

7. .github/workflows/
   - ci.yml (using golden-pipeline.yml)

Follow:
- library/hld-standards.md (Hexagonal, Event-Driven, mTLS)
- library/compliance.md (NIS2, ISO27001)
- devops-libs templates and conventions
```

**Result:** Cursor generates all files with proper structure

## 📋 Checklist: What Cursor Can Generate

- ✅ **Mermaid diagrams** (system, sequence, component, deployment)
- ✅ **Markdown documents** (HLD, ADRs, runbooks)
- ✅ **Terraform code** (infrastructure as code)
- ✅ **OpenAPI specs** (API contracts)
- ✅ **Dockerfiles** (container images)
- ✅ **Kubernetes manifests** (deployments, services)
- ✅ **GitHub Actions workflows** (CI/CD)
- ✅ **Application code** (following patterns)
- ✅ **Database schemas** (SQL DDL)
- ✅ **Configuration files** (YAML, JSON, TOML)
- ✅ **Documentation** (README, guides, API docs)
- ✅ **Test code** (unit, integration, e2e)
- ✅ **Security configs** (policies, certificates)
- ✅ **Monitoring configs** (Prometheus, Grafana)

## 🎯 The Magic: How It Works

1. **You describe** what you want (in natural language)
2. **Cursor understands** context (reads your files, patterns, standards)
3. **Cursor generates** code/files following your patterns
4. **You review** and iterate if needed
5. **Cursor refines** based on feedback

**Key:** Cursor has access to:
- Your codebase (can read existing files)
- Your patterns (library/hld-standards.md)
- Your compliance rules (library/compliance.md)
- Your templates (devops-libs/)
- Your conventions (.github/CONVENTIONS.md)

So when you say "generate architecture", it uses ALL of this context!

---

**Try it now:**
1. Open Cursor Chat (`Cmd+L`)
2. Say: "Create a Mermaid system architecture diagram for a microservices API gateway"
3. Watch it generate the diagram code
4. Ask: "Now generate Terraform code for this architecture"
5. It creates the infrastructure code

That's how it works! 🚀
