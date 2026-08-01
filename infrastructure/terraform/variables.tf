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

variable "container_image_tag" {
  description = "Tag of the image in ECR that the task definition references. No image has been pushed yet as of Checkpoint 3 - CI/CD will push a real tag (e.g. a git SHA) before the task can actually run. Left as a variable rather than hardcoded 'latest' so CI can pin an immutable tag later."
  type        = string
  default     = "latest"
}

variable "container_port" {
  description = "Port the application container listens on (the Flask app in app/ binds to 5000)."
  type        = number
  default     = 5000
}

variable "task_cpu" {
  description = "Fargate task-level vCPU units (256 = 0.25 vCPU), matching the Architecture Gate cost estimate."
  type        = string
  default     = "256"
}

variable "allowed_ip_cidr" {
  description = "Your IP in CIDR form (e.g. 203.0.113.10/32), used to restrict ALB ingress for this lab. No default on purpose - must be supplied via a gitignored terraform.tfvars, never committed. Get your IP via https://checkip.amazonaws.com and append /32."
  type        = string
}

variable "task_memory" {
  description = "Fargate task-level memory in MiB (512 = 0.5 GB), matching the Architecture Gate cost estimate."
  type        = string
  default     = "512"
}
