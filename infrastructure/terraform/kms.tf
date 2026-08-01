# Customer-managed key for encryption at rest across the project (starting
# with CloudWatch Logs here; S3 and ECR will reference the same key when
# those resources are added). Note: KMS key deletion has an unavoidable
# 7-30 day minimum wait once scheduled - documented in docs/COST-TRACKER.md,
# not an oversight.
data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "kms_key_policy" {
  #checkov:skip=CKV_AWS_109:Resource "*" in a KMS key policy scopes to "this key" only - the policy is a resource-based policy already attached to a single CMK, not a general IAM policy. This is AWS's documented pattern for KMS key policies.
  #checkov:skip=CKV_AWS_111:Same false-positive pattern as CKV_AWS_109 for KMS resource-based key policies.
  #checkov:skip=CKV_AWS_356:Self-referencing the key's own ARN here would create a Terraform circular dependency (this data source feeds aws_kms_key.main, which would have to feed back into it). "*" is required and correct in this context.
  statement {
    sid       = "AllowAccountRootFullAccess"
    effect    = "Allow"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }

  statement {
    sid    = "AllowCloudWatchLogsEncryption"
    effect = "Allow"
    actions = [
      "kms:Encrypt*",
      "kms:Decrypt*",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:Describe*",
    ]
    resources = ["*"]

    principals {
      type        = "Service"
      identifiers = ["logs.${var.aws_region}.amazonaws.com"]
    }

    condition {
      test     = "ArnLike"
      variable = "kms:EncryptionContext:aws:logs:arn"
      values   = ["arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:*"]
    }
  }
}

resource "aws_kms_key" "main" {
  description             = "Customer-managed key for ${var.project_name} encryption at rest"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.kms_key_policy.json

  tags = {
    Name = "${var.project_name}-kms-key"
  }
}

resource "aws_kms_alias" "main" {
  name          = "alias/${var.project_name}"
  target_key_id = aws_kms_key.main.key_id
}
