# Infrastructure (Terraform)

AWS infrastructure for the DevOps Architecture stack.

## Resources

- **VPC** - Network isolation with public/private subnets
- **EKS** - Managed Kubernetes cluster with node groups
- **S3 (artifacts)** - CI/CD build artifacts, backups
- **S3 (ml-models)** - AI/ML model storage for LLMOps

## Usage

```bash
# Initialize
terraform init

# Plan (copy tfvars first)
cp terraform.tfvars.example terraform.tfvars
terraform plan

# Apply
terraform apply
```

## Backend

Configure S3 backend for state (recommended for team use):

```hcl
terraform init -backend-config="bucket=YOUR_BUCKET" \
  -backend-config="key=devops-architecture/terraform.tfstate" \
  -backend-config="region=eu-west-1"
```
