# Secure Document Management API - Infrastructure as Code
# Terraform configuration for AWS deployment

terraform {
  required_version = ">= 1.5.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
  }

  backend "s3" {
    bucket = "terraform-state-bucket"
    key    = "secure-document-api/terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Project     = "SecureDocumentAPI"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

# Data sources
data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}

# VPC Module
module "vpc" {
  source = "./modules/vpc"
  
  vpc_name             = "${var.project_name}-vpc"
  vpc_cidr             = var.vpc_cidr
  availability_zones   = slice(data.aws_availability_zones.available.names, 0, 2)
  enable_nat_gateway   = true
  enable_vpn_gateway   = false
  enable_dns_hostnames = true
  enable_dns_support   = true
  
  public_subnet_tags = {
    "kubernetes.io/role/elb" = "1"
  }
  
  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = "1"
  }
}

# EKS Cluster Module
module "eks" {
  source = "./modules/eks-cluster"
  
  cluster_name    = "${var.project_name}-eks"
  vpc_id          = module.vpc.vpc_id
  subnet_ids      = module.vpc.private_subnet_ids
  node_group_size = var.eks_node_group_size
  
  depends_on = [module.vpc]
}

# RDS PostgreSQL Module (Primary)
module "rds_primary" {
  source = "./modules/rds"
  
  db_name           = "${var.project_name}db"
  db_instance_class = var.rds_instance_class
  allocated_storage = var.rds_allocated_storage
  
  vpc_id              = module.vpc.vpc_id
  subnet_ids          = module.vpc.private_subnet_ids
  allowed_cidr_blocks = [module.vpc.vpc_cidr_block]
  
  backup_retention_period = 30
  backup_window          = "03:00-04:00"
  maintenance_window     = "mon:04:00-mon:05:00"
  
  enable_encryption = true
  kms_key_id        = aws_kms_key.rds_key.id
  
  tags = {
    Name = "${var.project_name}-rds-primary"
  }
}

# RDS Read Replica
module "rds_replica" {
  source = "./modules/rds"
  
  db_name           = "${var.project_name}db-replica"
  replicate_source_db = module.rds_primary.db_instance_id
  db_instance_class = var.rds_instance_class
  
  vpc_id              = module.vpc.vpc_id
  subnet_ids          = module.vpc.private_subnet_ids
  allowed_cidr_blocks = [module.vpc.vpc_cidr_block]
  
  enable_encryption = true
  kms_key_id        = aws_kms_key.rds_key.id
  
  tags = {
    Name = "${var.project_name}-rds-replica"
  }
}

# ElastiCache Redis Module
module "redis" {
  source = "./modules/elasticache"
  
  cluster_id         = "${var.project_name}-redis"
  node_type          = var.redis_node_type
  num_cache_nodes    = 2
  engine_version     = "7.0"
  
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids
  
  security_group_ids = [aws_security_group.redis.id]
  
  at_rest_encryption_enabled = true
  transit_encryption_enabled  = true
  auth_token_enabled         = true
  
  tags = {
    Name = "${var.project_name}-redis"
  }
}

# OpenSearch Domain
resource "aws_opensearch_domain" "search" {
  domain_name    = "${var.project_name}-search"
  engine_version = "OpenSearch_2.11"

  cluster_config {
    instance_type            = var.opensearch_instance_type
    instance_count           = 2
    dedicated_master_enabled = true
    dedicated_master_type    = var.opensearch_master_type
    dedicated_master_count   = 3
  }

  ebs_options {
    ebs_enabled = true
    volume_type = "gp3"
    volume_size = 100
  }

  vpc_options {
    subnet_ids         = slice(module.vpc.private_subnet_ids, 0, 2)
    security_group_ids = [aws_security_group.opensearch.id]
  }

  encrypt_at_rest {
    enabled    = true
    kms_key_id = aws_kms_key.opensearch_key.id
  }

  node_to_node_encryption {
    enabled = true
  }

  domain_endpoint_options {
    enforce_https       = true
    tls_security_policy = "Policy-Min-TLS-1-2-2019-07"
  }

  advanced_security_options {
    enabled                        = true
    internal_user_database_enabled = true
    master_user_options {
      master_user_name     = var.opensearch_master_user
      master_user_password = var.opensearch_master_password
    }
  }

  log_publishing_options {
    cloudwatch_log_group_arn = aws_cloudwatch_log_group.opensearch.arn
    log_type                 = "INDEX_SLOW_LOGS"
  }

  tags = {
    Name = "${var.project_name}-opensearch"
  }
}

# S3 Buckets
module "s3_documents" {
  source = "./modules/s3"
  
  bucket_name = "${var.project_name}-documents-${data.aws_caller_identity.current.account_id}"
  
  versioning_enabled = true
  encryption_enabled = true
  kms_key_id         = aws_kms_key.s3_key.id
  
  lifecycle_rules = [
    {
      id      = "transition-to-ia"
      enabled = true
      transitions = [
        {
          days          = 90
          storage_class = "STANDARD_IA"
        }
      ]
    },
    {
      id      = "transition-to-glacier"
      enabled = true
      transitions = [
        {
          days          = 365
          storage_class = "GLACIER"
        }
      ]
    }
  ]
  
  replication_configuration = {
    role = aws_iam_role.s3_replication.arn
    rules = [
      {
        id     = "replicate-to-backup"
        status = "Enabled"
        destination = {
          bucket = module.s3_backup.bucket_arn
        }
      }
    ]
  }
}

module "s3_backup" {
  source = "./modules/s3"
  
  bucket_name = "${var.project_name}-backup-${data.aws_caller_identity.current.account_id}"
  
  versioning_enabled = true
  encryption_enabled = true
  kms_key_id         = aws_kms_key.s3_key.id
}

# KMS Keys
resource "aws_kms_key" "rds_key" {
  description             = "KMS key for RDS encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  
  tags = {
    Name = "${var.project_name}-rds-key"
  }
}

resource "aws_kms_key" "s3_key" {
  description             = "KMS key for S3 encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  
  tags = {
    Name = "${var.project_name}-s3-key"
  }
}

resource "aws_kms_key" "opensearch_key" {
  description             = "KMS key for OpenSearch encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  
  tags = {
    Name = "${var.project_name}-opensearch-key"
  }
}

# Security Groups
resource "aws_security_group" "redis" {
  name        = "${var.project_name}-redis-sg"
  description = "Security group for Redis"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = [module.vpc.vpc_cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-redis-sg"
  }
}

resource "aws_security_group" "opensearch" {
  name        = "${var.project_name}-opensearch-sg"
  description = "Security group for OpenSearch"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [module.vpc.vpc_cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-opensearch-sg"
  }
}

# CloudWatch Log Groups
resource "aws_cloudwatch_log_group" "opensearch" {
  name              = "/aws/opensearch/${var.project_name}"
  retention_in_days = 30
}

# IAM Role for S3 Replication
resource "aws_iam_role" "s3_replication" {
  name = "${var.project_name}-s3-replication-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "s3_replication" {
  role = aws_iam_role.s3_replication.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetReplicationConfiguration",
          "s3:ListBucket"
        ]
        Resource = [
          module.s3_documents.bucket_arn,
          "${module.s3_documents.bucket_arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:ReplicateObject",
          "s3:ReplicateDelete",
          "s3:ReplicateTags",
          "s3:GetObjectVersionTagging"
        ]
        Resource = "${module.s3_backup.bucket_arn}/*"
      }
    ]
  })
}

# Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "eks_cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = module.eks.cluster_endpoint
}

output "rds_endpoint" {
  description = "RDS primary endpoint"
  value       = module.rds_primary.db_endpoint
  sensitive   = true
}

output "redis_endpoint" {
  description = "Redis endpoint"
  value       = module.redis.endpoint
  sensitive   = true
}

output "opensearch_endpoint" {
  description = "OpenSearch endpoint"
  value       = aws_opensearch_domain.search.endpoint
  sensitive   = true
}

output "s3_bucket_name" {
  description = "S3 documents bucket name"
  value       = module.s3_documents.bucket_name
}
