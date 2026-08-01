# HTTP only (port 80) - no ACM certificate/domain in scope for this lab
# (documented limitation, see docs/SECURITY-CONTROLS.md). A production
# deployment would terminate TLS here with an ACM cert on port 443.
#trivy:ignore:AWS-0053 Intentionally public-facing - this is the sole internet-facing tier of the defense-in-depth design (app itself has no public IP). Documented in docs/SECURITY-CONTROLS.md.
resource "aws_lb" "main" {
  #checkov:skip=CKV_AWS_150:Deletion protection intentionally off - this ALB must be destroyable via `terraform destroy` in the same session per the project's cost/teardown discipline.
  #checkov:skip=CKV_AWS_91:Access logging requires an S3 bucket, which is out of scope for this checkpoint (ALB/ECS service only). Deferred to a future storage/logging checkpoint; documented in docs/SECURITY-CONTROLS.md.
  #checkov:skip=CKV2_AWS_20:No ACM certificate/domain in scope for this lab (documented limitation) - there is no HTTPS listener to redirect to.
  #checkov:skip=CKV2_AWS_28:WAF is a real recurring cost ($5+/month base per Web ACL) and is explicitly gated as its own separate approval decision per project rules, not bundled into the ALB/ECS-service checkpoint. Documented in docs/SECURITY-CONTROLS.md.
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = aws_subnet.public[*].id

  drop_invalid_header_fields = true

  tags = {
    Name = "${var.project_name}-alb"
  }
}

resource "aws_lb_target_group" "app" {
  #checkov:skip=CKV_AWS_378:HTTP-only for this lab - no ACM certificate/domain in scope (documented limitation, see docs/SECURITY-CONTROLS.md).
  name        = "${var.project_name}-tg"
  port        = var.container_port
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip" # required for awsvpc-mode Fargate tasks

  health_check {
    path                = "/health"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name = "${var.project_name}-tg"
  }
}

#trivy:ignore:AWS-0054 HTTP-only for this lab - no ACM certificate/domain in scope (documented limitation, see docs/SECURITY-CONTROLS.md). Production would terminate TLS here with an ACM cert on 443.
resource "aws_lb_listener" "http" {
  #checkov:skip=CKV_AWS_2:HTTP-only for this lab - no ACM certificate/domain in scope (documented limitation, see docs/SECURITY-CONTROLS.md). Production would terminate TLS here with an ACM cert on 443.
  #checkov:skip=CKV_AWS_103:Same as CKV_AWS_2 - no TLS listener exists at all in this lab, so a minimum TLS version doesn't apply.
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
