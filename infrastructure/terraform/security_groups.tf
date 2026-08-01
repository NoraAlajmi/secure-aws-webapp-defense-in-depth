# Three security groups, one per tier, using standalone rule resources
# (not inline ingress/egress blocks) so the ALB -> task -> endpoints chain
# can reference each other's IDs without creating a circular dependency
# between the security group resources themselves.

resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "Public-facing ALB - restricted to allowed_ip_cidr for this lab"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-alb-sg"
  }
}

resource "aws_security_group" "fargate_task" {
  name        = "${var.project_name}-fargate-task-sg"
  description = "Fargate task - no public IP, reachable only from the ALB"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-fargate-task-sg"
  }
}

resource "aws_security_group" "vpc_endpoints" {
  name        = "${var.project_name}-vpc-endpoints-sg"
  description = "VPC interface endpoints - reachable only from the Fargate task"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-vpc-endpoints-sg"
  }
}

# --- ALB security group rules ---

resource "aws_vpc_security_group_ingress_rule" "alb_from_allowed_ip" {
  security_group_id = aws_security_group.alb.id
  description       = "HTTP from the allowed test IP only - see docs/SECURITY-CONTROLS.md (no ACM/domain in scope, HTTP not HTTPS)"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = var.allowed_ip_cidr
}

resource "aws_vpc_security_group_egress_rule" "alb_to_task" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Forward to the Fargate task"
  from_port                    = var.container_port
  to_port                      = var.container_port
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.fargate_task.id
}

# --- Fargate task security group rules ---

resource "aws_vpc_security_group_ingress_rule" "task_from_alb" {
  security_group_id            = aws_security_group.fargate_task.id
  description                  = "Only the ALB can reach the task"
  from_port                    = var.container_port
  to_port                      = var.container_port
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.alb.id
}

resource "aws_vpc_security_group_egress_rule" "task_to_vpc_endpoints" {
  security_group_id            = aws_security_group.fargate_task.id
  description                  = "HTTPS to VPC interface endpoints (ECR, logs, Secrets Manager) - no other route exists"
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.vpc_endpoints.id
}

resource "aws_vpc_security_group_egress_rule" "task_dns_udp" {
  security_group_id = aws_security_group.fargate_task.id
  description       = "DNS to the VPC resolver - required to resolve the endpoints' private DNS names"
  from_port         = 53
  to_port           = 53
  ip_protocol       = "udp"
  cidr_ipv4         = var.vpc_cidr
}

resource "aws_vpc_security_group_egress_rule" "task_dns_tcp" {
  security_group_id = aws_security_group.fargate_task.id
  description       = "DNS to the VPC resolver (TCP fallback)"
  from_port         = 53
  to_port           = 53
  ip_protocol       = "tcp"
  cidr_ipv4         = var.vpc_cidr
}

# --- VPC endpoints security group rules ---

resource "aws_vpc_security_group_ingress_rule" "vpc_endpoints_from_task" {
  security_group_id            = aws_security_group.vpc_endpoints.id
  description                  = "HTTPS from the Fargate task only"
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.fargate_task.id
}

#trivy:ignore:AWS-0104 Destination is the endpoint ENI itself (an AWS-managed PrivateLink interface, not a general host); AWS doesn't publish a narrower per-endpoint CIDR to scope to. Documented in docs/SECURITY-CONTROLS.md.
resource "aws_vpc_security_group_egress_rule" "vpc_endpoints_egress" {
  security_group_id = aws_security_group.vpc_endpoints.id
  description       = "HTTPS only - endpoint ENIs only ever talk to AWS APIs"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}
