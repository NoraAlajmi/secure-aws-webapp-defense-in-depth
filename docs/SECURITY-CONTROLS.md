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

**ECS execution role vs. task role**, deliberately kept separate:
- The **execution role** is assumed by the ECS agent itself (not application
  code) to pull the image from ECR, write container logs, and fetch the app
  secret from Secrets Manager during container startup. Scoped to exactly
  those actions on exactly those resources (the one ECR repo, the one
  secret, the one KMS key) — not account-wide.
- The **task role** is assumed by the application code running inside the
  container. It starts empty at this checkpoint (no app code exists yet to
  define what it needs) and gets permissions added only once there's an
  actual requirement — never granted speculatively.

## Network

- No NAT Gateway. The Fargate task in the private subnet reaches only
  specific AWS service endpoints (ECR, CloudWatch Logs, Secrets Manager, S3)
  via VPC PrivateLink interface and gateway endpoints — no route to the
  general internet exists from the task's subnet.
- The Application Load Balancer is the only internet-facing component.
- Security groups are scoped per tier (ALB → task, task → endpoints), not
  broadly opened.

## Encryption

- Single customer-managed KMS key, used consistently across the project:
  CloudWatch Log Groups (VPC flow logs, app logs), the ECR repository
  (image layers), and the Secrets Manager secret. S3 will reference the
  same key once storage resources are added.
- The application secret is never a plaintext value in source: Terraform
  generates it (`random_password`) and only the mechanism for injecting it
  into the container (via the `secrets` block, not an environment variable)
  is committed.
- Key rotation enabled on the CMK. Key deletion has an unavoidable 7-30 day
  minimum wait once scheduled — see docs/COST-TRACKER.md.

## Logging and Monitoring

- Two CloudWatch Log Groups, both KMS-encrypted with 7-day explicit
  retention (never "Never expire"): VPC Flow Logs (network-level
  visibility) and application container logs (awslogs driver on the
  Fargate task definition).
- Container Insights is intentionally not enabled — see Accepted Risks.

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

All entries below are documented, scoped skip/ignore annotations in the
Terraform source itself (not blanket suppressions) — re-verified clean on
every scan across Checkov, TFLint, and Trivy config scanning.

| Check | Tool | Resource | Why accepted |
|---|---|---|---|
| CKV_AWS_109, CKV_AWS_111, CKV_AWS_356 | Checkov | `aws_iam_policy_document.kms_key_policy` (kms.tf) | `Resource: "*"` in a KMS key policy scopes to "this key only" — it's a resource-based policy already attached to a single CMK, not a general IAM policy. This is AWS's own documented pattern for KMS key policies. Self-referencing the key's own ARN would create a Terraform circular dependency (the policy document feeds the key resource, which would have to feed back into the policy). |
| CKV_AWS_338 | Checkov | `aws_cloudwatch_log_group.vpc_flow_logs`, `aws_cloudwatch_log_group.app` (logging.tf) | 7-day retention is a deliberate cost-control choice for this lab/portfolio project (see docs/COST-TRACKER.md and the project's cost policy), not a compliance-driven production log group. Retention is explicit, never "Never expire," per project rules — it's just short by design. |
| CKV_AWS_65 | Checkov | `aws_ecs_cluster.main` (ecs.tf) | Container Insights costs ~$4.80/month even for one cluster/service/task (16 custom metrics × $0.30/metric, verified against current CloudWatch pricing), with no session-scoped way to disable it automatically. Not justified when ECS console screenshots already demonstrate the deployment for portfolio purposes. |
| CKV2_AWS_57 | Checkov | `aws_secretsmanager_secret.app` (secrets.tf) | The secret is a synthetic placeholder (`random_password`) demonstrating the Secrets Manager → ECS injection pattern, not a real backing credential anything actually rotates against. Automatic rotation requires a rotation Lambda — added cost/complexity not justified until a real credential exists. Production deployment would enable this tied to the real credential source. |
| AWS-0104 | Trivy (tfsec rules) | `aws_security_group.vpc_endpoints` egress (security_groups.tf) | Destination is the VPC interface endpoint's own ENI — an AWS-managed PrivateLink interface, not a general-purpose host. AWS doesn't publish a narrower per-endpoint CIDR to scope egress to; this is standard practice for endpoint security groups. |
| CKV_AWS_2, CKV_AWS_103, CKV_AWS_378, AWS-0054 | Checkov, Trivy | `aws_lb_listener.http`, `aws_lb_target_group.app` (alb.tf) | No ACM certificate or domain is in scope for this lab — the ALB is HTTP-only on port 80. A production deployment would terminate TLS here with an ACM cert on 443. This is a documented limitation, not an oversight (see README and Architecture Gate notes). |
| CKV2_AWS_20 | Checkov | `aws_lb.main` (alb.tf) | Follows directly from the HTTP-only decision above — there's no HTTPS listener to redirect to. |
| CKV2_AWS_28 | Checkov | `aws_lb.main` (alb.tf) | AWS WAF is a real recurring cost (~$5+/month base per Web ACL, plus per-rule and per-request charges) and is explicitly called out in the project's rules as requiring its own separate cost-approval gate before use — not bundled into this checkpoint's ALB/ECS-service scope. |
| AWS-0053 | Trivy (tfsec rules) | `aws_lb.main` (alb.tf) | Intentionally public-facing — this is the sole internet-facing tier of the defense-in-depth design; the application itself has no public IP and sits in a private subnet behind it. |

**Additional accepted risk (not a scanner finding):** the ALB's ingress security group rule is restricted to `var.allowed_ip_cidr` (a single IP, supplied via a gitignored `terraform.tfvars`), not `0.0.0.0/0`. This is a deliberate choice for a personal lab under active testing, not a scanner-driven decision — it minimizes exposure of an HTTP-only (unencrypted) listener during the test window.
