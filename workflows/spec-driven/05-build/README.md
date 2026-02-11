# Build Phase - Implementation Code
## Secure Document Management API

This directory contains the implementation code generated during the **Build Phase** of the Spec-Driven Architecture Factory workflow.

---

## Structure

```
05-build/
├── terraform/              # Infrastructure as Code
│   ├── main.tf            # Main Terraform configuration
│   └── variables.tf       # Terraform variables
├── api/                   # API Specifications
│   └── openapi.yaml       # OpenAPI 3.0 specification
├── docker/                # Container Definitions
│   └── Dockerfile.document-upload  # Dockerfile for upload service
├── kubernetes/            # Kubernetes Manifests
│   ├── deployment.yaml   # Deployment, Service, HPA, PDB
│   └── istio-virtualservice.yaml  # Service mesh configuration
└── application/           # Application Code (Example)
    └── src/
        ├── domain/        # Domain entities (Hexagonal Architecture)
        ├── application/   # Use cases and ports
        └── adapters/      # Infrastructure adapters (not shown)
```

---

## Prerequisites

- **Terraform** >= 1.5.0
- **AWS CLI** configured
- **kubectl** configured for EKS
- **Docker** for building containers
- **Node.js** 20+ (for application code)

---

## Deployment Steps

### 1. Infrastructure Deployment (Terraform)

```bash
cd terraform

# Initialize Terraform
terraform init

# Review plan
terraform plan

# Apply infrastructure
terraform apply
```

**What gets created:**
- VPC with public/private subnets
- EKS cluster
- RDS PostgreSQL (primary + replica)
- ElastiCache Redis
- OpenSearch domain
- S3 buckets (documents + backup)
- KMS keys for encryption
- Security groups and IAM roles

---

### 2. Build and Push Docker Images

```bash
# Build Docker image
docker build -f docker/Dockerfile.document-upload -t secure-document-api/document-upload:1.0.0 .

# Tag for ECR
docker tag secure-document-api/document-upload:1.0.0 \
  ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/secure-document-api/document-upload:1.0.0

# Push to ECR
aws ecr get-login-password --region us-east-1 | \
  docker login --username AWS --password-stdin ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com

docker push ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/secure-document-api/document-upload:1.0.0
```

---

### 3. Deploy to Kubernetes

```bash
# Create namespace and secrets
kubectl create namespace secure-document-api

# Create ConfigMap
kubectl create configmap app-config \
  --from-literal=s3-bucket=secure-document-api-documents-ACCOUNT_ID \
  --from-literal=aws-region=us-east-1 \
  -n secure-document-api

# Create secrets (use your actual values)
kubectl create secret generic database-credentials \
  --from-literal=url=postgresql://user:pass@rds-endpoint:5432/dbname \
  -n secure-document-api

kubectl create secret generic redis-credentials \
  --from-literal=url=redis://redis-endpoint:6379 \
  -n secure-document-api

kubectl create secret generic kms-credentials \
  --from-literal=key-id=arn:aws:kms:us-east-1:ACCOUNT_ID:key/KEY_ID \
  -n secure-document-api

# Deploy application
kubectl apply -f kubernetes/deployment.yaml

# Deploy Istio configuration
kubectl apply -f kubernetes/istio-virtualservice.yaml
```

---

### 4. Verify Deployment

```bash
# Check pods
kubectl get pods -n secure-document-api

# Check services
kubectl get svc -n secure-document-api

# Check HPA
kubectl get hpa -n secure-document-api

# View logs
kubectl logs -f deployment/document-upload-service -n secure-document-api
```

---

## Architecture Implementation

### Hexagonal Architecture

The application code follows **Hexagonal Architecture** (Ports & Adapters):

- **Domain Layer** (`domain/`): Core business logic, entities, no dependencies
- **Application Layer** (`application/`): Use cases, ports (interfaces)
- **Adapters** (`adapters/`): Infrastructure implementations (REST, S3, Database)

**Example Flow:**
```
REST Adapter → UploadPort → UploadDocumentUseCase → StoragePort → S3 Adapter
```

### Security Features

- ✅ **mTLS**: Istio service mesh enforces mutual TLS between services
- ✅ **Zero-Trust**: Network policies restrict inter-pod communication
- ✅ **Encryption**: KMS-managed encryption keys for S3 and databases
- ✅ **RBAC**: Kubernetes RBAC + application-level permissions
- ✅ **Non-root containers**: Containers run as non-root user (UID 1001)

### Observability

- **Health Checks**: `/health` and `/ready` endpoints
- **Metrics**: Prometheus metrics exposed on `/metrics`
- **Logging**: Structured JSON logs with correlation IDs
- **Tracing**: Distributed tracing via Istio

---

## API Testing

Once deployed, test the API:

```bash
# Get API Gateway endpoint
export API_ENDPOINT=https://api.example.com

# Login
TOKEN=$(curl -X POST $API_ENDPOINT/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"user@example.com","password":"password"}' \
  | jq -r '.token')

# Upload document
curl -X POST $API_ENDPOINT/api/v1/documents \
  -H "Authorization: Bearer $TOKEN" \
  -F "file=@document.pdf" \
  -F "metadata={\"title\":\"Test Document\",\"tags\":[\"test\"]}"

# List documents
curl -X GET $API_ENDPOINT/api/v1/documents \
  -H "Authorization: Bearer $TOKEN"

# Search documents
curl -X GET "$API_ENDPOINT/api/v1/search?q=test" \
  -H "Authorization: Bearer $TOKEN"
```

---

## Compliance Checklist

Before production deployment, ensure:

- ✅ Infrastructure deployed via Terraform
- ✅ Encryption enabled (at rest and in transit)
- ✅ Network policies configured (zero-trust)
- ✅ Secrets managed securely (AWS Secrets Manager/KMS)
- ✅ Monitoring and alerting configured
- ✅ Backup and DR procedures tested
- ✅ Security scanning integrated in CI/CD
- ✅ Compliance monitoring enabled

---

## Next Steps

1. **Complete Application Code**: Implement remaining services (Storage, Search, Identity)
2. **CI/CD Pipeline**: Set up GitHub Actions for automated deployment
3. **Monitoring**: Configure Prometheus, Grafana, and alerting
4. **Security Scanning**: Integrate Snyk, Trivy in CI/CD
5. **Load Testing**: Perform load tests to validate scalability
6. **Disaster Recovery**: Test DR procedures

---

## Related Documents

- **Stage 1 (Ingest):** `../01-ingest/asrs-extracted.md`
- **Stage 2 (Design):** `../02-design/hld.md`
- **Stage 4 (License):** `../04-license/compliance-verification.md`

---

*This implementation follows the Spec-Driven Architecture Factory workflow.*
