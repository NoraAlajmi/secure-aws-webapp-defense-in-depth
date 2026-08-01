# VPC Flow Logs — network visibility for the whole VPC. Retention is set
# explicitly (never "Never expire") to bound CloudWatch storage cost.
resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  #checkov:skip=CKV_AWS_338:7-day retention is a deliberate cost-control choice for this lab/portfolio project (see docs/COST-TRACKER.md and cost policy), not a compliance-driven production log group. Documented in docs/SECURITY-CONTROLS.md accepted risks.
  name              = "/${var.project_name}/vpc-flow-logs"
  retention_in_days = 7
  kms_key_id        = aws_kms_key.main.arn

  tags = {
    Name = "${var.project_name}-vpc-flow-logs"
  }
}

data "aws_iam_policy_document" "flow_logs_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["vpc-flow-logs.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "vpc_flow_logs" {
  name               = "${var.project_name}-vpc-flow-logs-role"
  assume_role_policy = data.aws_iam_policy_document.flow_logs_assume_role.json
}

# Least privilege: this role can only write to the one log group above, not
# to CloudWatch Logs generally.
data "aws_iam_policy_document" "flow_logs_publish" {
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams",
    ]
    resources = ["${aws_cloudwatch_log_group.vpc_flow_logs.arn}:*"]
  }
}

resource "aws_iam_role_policy" "vpc_flow_logs_publish" {
  name   = "${var.project_name}-vpc-flow-logs-publish"
  role   = aws_iam_role.vpc_flow_logs.id
  policy = data.aws_iam_policy_document.flow_logs_publish.json
}

resource "aws_flow_log" "vpc" {
  vpc_id               = aws_vpc.main.id
  traffic_type         = "ALL"
  log_destination_type = "cloud-watch-logs"
  log_destination      = aws_cloudwatch_log_group.vpc_flow_logs.arn
  iam_role_arn         = aws_iam_role.vpc_flow_logs.arn

  tags = {
    Name = "${var.project_name}-vpc-flow-log"
  }
}

# Application container logs (awslogs driver, referenced from the Fargate
# task definition in ecs.tf). Same retention/encryption pattern as the VPC
# flow log group above.
resource "aws_cloudwatch_log_group" "app" {
  #checkov:skip=CKV_AWS_338:7-day retention is a deliberate cost-control choice for this lab/portfolio project (see docs/COST-TRACKER.md and cost policy), not a compliance-driven production log group. Documented in docs/SECURITY-CONTROLS.md accepted risks.
  name              = "/${var.project_name}/app"
  retention_in_days = 7
  kms_key_id        = aws_kms_key.main.arn

  tags = {
    Name = "${var.project_name}-app-logs"
  }
}
