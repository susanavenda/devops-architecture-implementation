variable "project_name" {
  description = "Project name prefix"
  type        = string
  default     = "aap"
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "db_password" {
  description = "PostgreSQL password for AAP"
  type        = string
  sensitive   = true
}
