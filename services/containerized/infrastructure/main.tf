# Infrastructure for Containerized Apps
# Uses devops-toolkit modules for all infrastructure concerns

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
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
      Project = "containerized-apps"
    }
  )
}

# EKS Cluster for containerized applications
module "eks" {
  source = "github.com/susanavenda/devops-toolkit//terraform/modules/eks-cluster?ref=main"

  cluster_name      = "${var.project_name}-cluster"
  kubernetes_version = var.kubernetes_version
  subnet_ids        = module.vpc.private_subnet_ids

  node_groups = {
    general = {
      instance_types  = ["t3.medium"]
      capacity_type   = "ON_DEMAND"
      disk_size       = 20
      ami_type        = "AL2_x86_64"
      desired_size    = 2
      max_size        = 4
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
      Project = "containerized-apps"
    }
  )
}
