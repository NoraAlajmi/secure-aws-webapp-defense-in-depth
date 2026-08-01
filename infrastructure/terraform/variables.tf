variable "aws_region" {
  description = "AWS region for all project resources."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project tag value used across all resources."
  type        = string
  default     = "secure-aws-webapp"
}

variable "environment" {
  description = "Environment tag value."
  type        = string
  default     = "lab"
}

variable "owner" {
  description = "Owner tag value."
  type        = string
  default     = "Nora"
}

variable "delete_after" {
  description = "Planned deletion date for all tagged resources (YYYY-MM-DD). Update per session."
  type        = string
  default     = "2026-08-31"
}

variable "vpc_cidr" {
  description = "CIDR block for the project VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones used for the public (ALB) subnets. AWS requires an ALB to span at least two AZs."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets, one per AZ in availability_zones, in the same order."
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "private_subnet_cidr" {
  description = "CIDR block for the single private subnet that hosts the Fargate task. Pinned to one AZ (availability_zones[0]) since the task runs at desired_count = 1 with no HA requirement in this lab."
  type        = string
  default     = "10.0.10.0/24"
}
