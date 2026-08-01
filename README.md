# Secure AWS Web Application Deployment — Defense in Depth

A production-style AWS security portfolio project demonstrating layered security
controls, infrastructure as code, and cost-aware cloud engineering practice.

## Status

🚧 In progress. This repository is being built incrementally, checkpoint by
checkpoint, with evidence and cost tracking committed alongside each change.
See [docs/COST-TRACKER.md](docs/COST-TRACKER.md) for live cost accounting and
[docs/TEARDOWN-REPORT.md](docs/TEARDOWN-REPORT.md) for teardown verification
once infrastructure has been built and destroyed.

## Project Goals

- Secure, defense-in-depth AWS architecture (public/private network tiers,
  least-privilege network access via VPC endpoints instead of a NAT gateway)
- Infrastructure as Code with Terraform
- Container security (image scanning, minimal IAM permissions per task)
- IAM least privilege
- Network security (security groups, private subnets, no unnecessary public
  IPv4 exposure)
- Encryption at rest and in transit
- Logging and monitoring with explicit, bounded retention
- CI/CD security (GitHub Actions with OIDC, no long-lived AWS credentials)
- Automated vulnerability and secret scanning
- Cost governance on an AWS Free Plan account
- Complete, verified teardown and cleanup

## Architecture

Application traffic reaches a public Application Load Balancer, which routes
to a single ECS Fargate task running in a private subnet. The task has no
public IP address and no route to the general internet — it can reach only
the specific AWS services it needs (ECR, CloudWatch Logs, Secrets Manager,
S3) through VPC PrivateLink interface/gateway endpoints. This was chosen over
a NAT Gateway because it is both cheaper and a stronger least-privilege
network boundary: the task simply has no path to arbitrary internet
destinations.

Full architecture diagrams and decision records live in
[docs/architecture/](docs/architecture/).

## IAM Design Note

Due to AWS Free Plan constraints, this single-account lab uses an
MFA-protected IAM bootstrap administrator without access keys. Workload and
CI/CD access use temporary IAM role credentials through GitHub OIDC. IAM
Identity Center with AWS Organizations is documented as the recommended
production migration path — see
[docs/SECURITY-CONTROLS.md](docs/SECURITY-CONTROLS.md).

## Repository Structure

```
app/                    Application source code
infrastructure/terraform/  Terraform IaC
security/               Security scanning configuration and policies
scripts/                Operational scripts, including teardown
docs/                   Architecture, security, cost, and test documentation
evidence/               Screenshots and scan output supporting each checkpoint
.github/workflows/      CI/CD pipelines
```

## Cost Governance

This project runs on an AWS Free Plan account with a $5/month budget ceiling
and preventive controls (no NAT Gateway, no ALB/Fargate left running
unattended, explicit CloudWatch log retention, tagged and destroy-dated
resources). See [docs/COST-TRACKER.md](docs/COST-TRACKER.md) for the full
resource-by-resource cost ledger.

## License

See [LICENSE](LICENSE).
