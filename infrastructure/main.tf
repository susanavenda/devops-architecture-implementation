# DevOps Architecture - Infrastructure
# Production-grade cloud infrastructure (AWS)

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.31"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }

  backend "s3" {
    # Configure via backend config or -backend-config
    # bucket         = "devops-arch-tfstate"
    # key            = "devops-architecture/terraform.tfstate"
    # region         = "eu-west-1"
    # dynamodb_table = "devops-arch-tfstate-lock"
  }
}

provider "aws" {
  region = var.aws_region
}

# VPC - Network foundation (consumes devops-libs - independent repo)
# Override: set TF_VAR_devops_libs_repo / ref for alternate sources (Note: Terraform requires static module source)
module "vpc" {
  source = "git::https://github.com/susanavenda/devops-libs//terraform-modules/vpc?ref=main"

  name       = "${var.project_name}-vpc"
  cidr_block = var.vpc_cidr_block

  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs

  enable_nat_gateway = true

  tags = merge(var.tags, { Project = var.project_name })
}

# EKS - Kubernetes cluster
module "eks" {
  source = "git::https://github.com/susanavenda/devops-libs//terraform-modules/eks-cluster?ref=main"

  cluster_name       = "${var.project_name}-cluster"
  kubernetes_version = var.kubernetes_version
  subnet_ids         = module.vpc.private_subnet_ids

  node_groups = var.node_groups

  tags = merge(var.tags, { Project = var.project_name })
}

# S3 - Artifacts and ML model storage
module "s3_artifacts" {
  source = "git::https://github.com/susanavenda/devops-libs//terraform-modules/s3?ref=main"

  bucket_name       = "${var.project_name}-artifacts-${random_id.bucket_suffix.hex}"
  enable_versioning = true

  lifecycle_rules = [
    {
      id                                   = "cleanup-old-artifacts"
      enabled                              = true
      expiration_days                      = 90
      noncurrent_version_expiration_days   = 30
      transitions = [
        { days = 30, storage_class = "STANDARD_IA" }
      ]
    }
  ]

  tags = merge(var.tags, { Project = var.project_name, Purpose = "artifacts" })
}

# S3 - ML models bucket (for AI/ML infrastructure)
module "s3_ml_models" {
  source = "git::https://github.com/susanavenda/devops-libs//terraform-modules/s3?ref=main"

  bucket_name       = "${var.project_name}-ml-models-${random_id.bucket_suffix.hex}"
  enable_versioning = true

  lifecycle_rules = [
    {
      id      = "ml-models-lifecycle"
      enabled = true
      noncurrent_version_expiration_days = 7
    }
  ]

  tags = merge(var.tags, { Project = var.project_name, Purpose = "ml-models" })
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}
