# Threat Model

_(To be completed alongside the Terraform network and application build.)_

## Assets

- Application container image and source code
- AWS IAM credentials and roles (bootstrap admin, CI/CD OIDC role, task
  roles)
- Data at rest in S3 (encrypted via KMS)
- Application logs

## Trust Boundaries

- Internet → Application Load Balancer (public)
- ALB → Fargate task (private subnet, no public IP)
- Fargate task → AWS services (via VPC PrivateLink only, no general internet
  egress)
- GitHub Actions → AWS (via OIDC-assumed, least-privilege role, session-scoped)

## Threats Considered

_(Filled in per component as it's built — e.g., compromised container image,
over-permissioned IAM role, exposed S3 bucket, leaked GitHub Actions
credentials, security group misconfiguration.)_

## Mitigations

_(Mapped to docs/SECURITY-CONTROLS.md as controls are implemented.)_
