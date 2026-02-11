# Infrastructure for Spring Boot Demo
# Uses devops-toolkit modules for all infrastructure concerns

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# VPC
module "vpc" {
  source = "github.com/susanavenda/devops-toolkit//terraform/modules/vpc?ref=main"

  name       = "${var.project_name}-vpc"
  cidr_block = var.vpc_cidr_block

  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs

  enable_nat_gateway = true

  tags = merge(
    var.tags,
    {
      Project = "spring-boot-demo"
    }
  )
}

# EKS Cluster for deploying Spring Boot app
module "eks" {
  source = "github.com/susanavenda/devops-toolkit//terraform/modules/eks-cluster?ref=main"

  cluster_name      = "${var.project_name}-cluster"
  kubernetes_version = var.kubernetes_version
  subnet_ids        = module.vpc.private_subnet_ids

  node_groups = {
    general = {
      instance_types  = ["t3.small"]
      capacity_type   = "ON_DEMAND"
      disk_size       = 20
      ami_type        = "AL2_x86_64"
      desired_size    = 1
      max_size        = 3
      min_size        = 1
      max_unavailable = 1
      labels = {
        role = "general"
      }
    }
  }

  tags = merge(
    var.tags,
    {
      Project = "spring-boot-demo"
    }
  )
}

# RDS PostgreSQL database
module "rds" {
  source = "github.com/susanavenda/devops-toolkit//terraform/modules/rds?ref=main"

  name          = "${var.project_name}-db"
  engine        = "postgres"
  engine_version = "15.4"
  instance_class = "db.t3.micro"

  db_name  = var.db_name
  username = var.db_username
  create_random_password = true

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids

  allowed_security_group_ids = [module.eks.cluster_security_group_id]

  backup_retention_period = 7
  deletion_protection     = false  # Set to true for production

  tags = merge(
    var.tags,
    {
      Project = "spring-boot-demo"
    }
  )
}
