# Screenshot / Evidence Plan

Every piece of evidence in [evidence/](../evidence/) is captured manually and
reviewed for technical correctness and sensitive information before being
committed. This file tracks what has been requested, captured, and reviewed
per checkpoint.

| Checkpoint | Evidence Item | Filename | Status |
|---|---|---|---|
| 0 | Preflight verification (identity, MFA, budgets, region) | _(verified via text confirmation, not screenshotted)_ | Complete |
| 1 | Repository initialization | _(verified via `gh repo view` output, no screenshot needed)_ | Complete |
| 2 | Terraform VPC/network baseline: fmt, validate, tflint, checkov | evidence/scan-results/terraform-validation-checkpoint2.txt, evidence/scan-results/checkov-checkpoint2.txt | Complete |
| 3 | ECR/Fargate task def/Secrets Manager/IAM: fmt, validate, tflint, checkov, trivy config | evidence/scan-results/terraform-validation-checkpoint3.txt, evidence/scan-results/checkov-checkpoint3.txt, evidence/scan-results/trivy-config-checkpoint3.txt | Complete |
| 4 | ALB/target group/ECS service local validation + app image scan | evidence/scan-results/terraform-validation-checkpoint4.txt, checkov-checkpoint4.txt, trivy-config-checkpoint4.txt, trivy-image-checkpoint4.txt | Complete |
| 4 | Deploy/test/destroy cycle (pending apply approval) | TBD - see Pre-Destruction Evidence Gate when we get there | Pending |

Screenshots are never requested for: passwords, access keys, secret keys,
session tokens, MFA codes/QR codes, AWS account ID, personal email, payment
information, or unnecessary account-specific ARNs.
