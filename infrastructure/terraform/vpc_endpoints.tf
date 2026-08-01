# Interface endpoints the Fargate task needs, pinned to the single private
# subnet the task runs in (see subnets.tf for the cost/HA rationale).
# $0.01/hr per AZ each — 4 endpoints x 1 AZ, not x2, keeps this cheaper than
# a NAT Gateway while giving the task no route to the general internet.
locals {
  interface_endpoint_services = [
    "ecr.api",
    "ecr.dkr",
    "logs",
    "secretsmanager",
  ]
}

resource "aws_vpc_endpoint" "interface" {
  for_each = toset(local.interface_endpoint_services)

  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.aws_region}.${each.value}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [aws_subnet.private.id]
  security_group_ids  = [aws_security_group.vpc_endpoints.id]
  private_dns_enabled = true

  tags = {
    Name = "${var.project_name}-vpce-${each.value}"
  }
}

# Gateway endpoint for S3 — required alongside the ECR endpoints because ECR
# image layers are physically stored in S3. Free (no hourly or per-GB
# charge), associated with the private route table.
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]

  tags = {
    Name = "${var.project_name}-vpce-s3"
  }
}
