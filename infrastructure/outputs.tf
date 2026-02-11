output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs for EKS"
  value       = module.vpc.private_subnet_ids
}

output "eks_cluster_endpoint" {
  description = "EKS cluster API endpoint"
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "s3_artifacts_bucket" {
  description = "S3 bucket for CI/CD artifacts"
  value       = module.s3_artifacts.bucket_name
}

output "s3_ml_models_bucket" {
  description = "S3 bucket for ML models"
  value       = module.s3_ml_models.bucket_name
}
