# Security group for VPC interface endpoints (ecr.api, ecr.dkr, logs,
# secretsmanager). Scoped to the private subnet's CIDR for now; will be
# tightened to reference the Fargate task's security group directly once
# that resource is created in the compute checkpoint.
resource "aws_security_group" "vpc_endpoints" {
  name        = "${var.project_name}-vpc-endpoints-sg"
  description = "Allow HTTPS from the private subnet to VPC interface endpoints"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTPS from private subnet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.private_subnet_cidr]
  }

  #trivy:ignore:AWS-0104 Destination is the endpoint ENI itself (an AWS-managed PrivateLink interface, not a general host); AWS doesn't publish a narrower per-endpoint CIDR to scope to. Documented in docs/SECURITY-CONTROLS.md.
  egress {
    description = "HTTPS only - endpoint ENIs only ever talk to AWS APIs"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-vpc-endpoints-sg"
  }
}
