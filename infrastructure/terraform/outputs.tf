output "vpc_id" {
  description = "ID of the project VPC."
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets (ALB placement)."
  value       = aws_subnet.public[*].id
}

output "private_subnet_id" {
  description = "ID of the private subnet (Fargate task placement)."
  value       = aws_subnet.private.id
}

output "vpc_endpoints_security_group_id" {
  description = "Security group ID attached to the VPC interface endpoints."
  value       = aws_security_group.vpc_endpoints.id
}

output "interface_endpoint_ids" {
  description = "Map of service name to VPC interface endpoint ID."
  value       = { for k, v in aws_vpc_endpoint.interface : k => v.id }
}

output "s3_gateway_endpoint_id" {
  description = "ID of the S3 gateway endpoint."
  value       = aws_vpc_endpoint.s3.id
}

output "ecr_repository_url" {
  description = "URL of the application ECR repository."
  value       = aws_ecr_repository.app.repository_url
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster."
  value       = aws_ecs_cluster.main.name
}

output "ecs_task_definition_arn" {
  description = "ARN of the latest app task definition revision."
  value       = aws_ecs_task_definition.app.arn
}

output "app_secret_arn" {
  description = "ARN of the application secret in Secrets Manager."
  value       = aws_secretsmanager_secret.app.arn
  sensitive   = true
}

output "alb_dns_name" {
  description = "Public DNS name of the ALB - use this to test the deployed app (http://<this>/health)."
  value       = aws_lb.main.dns_name
}

output "ecs_service_name" {
  description = "Name of the ECS service."
  value       = aws_ecs_service.app.name
}
