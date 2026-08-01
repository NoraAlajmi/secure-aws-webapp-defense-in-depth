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

_(None yet. Any manual Console change or accepted scan finding will be
recorded here with rationale.)_
