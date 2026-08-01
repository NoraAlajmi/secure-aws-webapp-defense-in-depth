# Security Controls

## IAM

Due to AWS Free Plan constraints, this single-account lab uses an
MFA-protected IAM bootstrap administrator (`nora-project-admin`) without
access keys. Workload and CI/CD access use temporary IAM role credentials
through GitHub OIDC. IAM Identity Center with AWS Organizations is documented
here as the recommended production migration path — this project's IAM setup
is intentionally not presented as an ideal production identity model.

As the project progresses:
- AdministratorAccess on `nora-project-admin` is reduced where practical
- Project-specific IAM roles with least privilege replace broad access
- Role assumption is used where appropriate
- GitHub OIDC is used for all CI/CD AWS access — no long-lived credentials
  are ever stored in GitHub Secrets

## Network

- No NAT Gateway. The Fargate task in the private subnet reaches only
  specific AWS service endpoints (ECR, CloudWatch Logs, Secrets Manager, S3)
  via VPC PrivateLink interface and gateway endpoints — no route to the
  general internet exists from the task's subnet.
- The Application Load Balancer is the only internet-facing component.
- Security groups are scoped per tier (ALB → task, task → endpoints), not
  broadly opened.

## Encryption

- Encryption at rest via a customer-managed KMS key (S3, logs, ECR).
- _(Details filled in as resources are built — see docs/COST-TRACKER.md for
  the KMS key's cost and lifecycle notes.)_

## Logging and Monitoring

- CloudWatch Log Groups with explicit, bounded retention (never "Never
  expire").
- VPC Flow Logs enabled for network visibility.

## CI/CD Security

- GitHub Actions uses GitHub OIDC and a least-privilege, temporary AWS IAM
  role — no permanent AWS keys are stored in GitHub Secrets.
- Terraform `plan` and `apply` are separate workflow steps; `apply` is never
  run automatically from an untrusted pull request and requires deliberate
  approval.
- Pipeline runs: `terraform fmt`, `terraform validate`, IaC security
  scanning (Checkov/TFLint), container scanning (Trivy), dependency
  scanning, and secret scanning (Gitleaks).

## Accepted Risks / Documented Exceptions

All four are documented, scoped `checkov:skip` annotations in the Terraform
source (not blanket suppressions) — re-verified clean on every scan.

| Check | Resource | Why accepted |
|---|---|---|
| CKV_AWS_109, CKV_AWS_111, CKV_AWS_356 | `aws_iam_policy_document.kms_key_policy` (kms.tf) | `Resource: "*"` in a KMS key policy scopes to "this key only" — it's a resource-based policy already attached to a single CMK, not a general IAM policy. This is AWS's own documented pattern for KMS key policies. Self-referencing the key's own ARN would create a Terraform circular dependency (the policy document feeds the key resource, which would have to feed back into the policy). |
| CKV_AWS_338 | `aws_cloudwatch_log_group.vpc_flow_logs` (logging.tf) | 7-day retention is a deliberate cost-control choice for this lab/portfolio project (see docs/COST-TRACKER.md and the project's cost policy), not a compliance-driven production log group. Retention is explicit, never "Never expire," per project rules — it's just short by design. |
