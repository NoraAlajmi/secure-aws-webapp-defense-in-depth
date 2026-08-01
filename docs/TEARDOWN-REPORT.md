# Teardown Report

This report is completed only after the Pre-Destruction Evidence Gate has
been satisfied and destruction has been explicitly approved. It records what
was destroyed, how, and how deletion was verified.

## Status

No infrastructure has been created yet. This report will be populated when
the project's AWS resources are torn down at the end of the active build/test
session.

## Verification Checklist (completed at actual teardown time)

- [ ] `terraform destroy` reports zero managed resources
- [ ] Console/CLI check in us-east-1 for: EC2 instances, EBS volumes/snapshots,
      Elastic IPs, load balancers, target groups, NAT gateways, ECS
      services/tasks/clusters, ECR repositories/images, CloudWatch log groups
      and alarms, S3 buckets/objects/versions, VPC endpoints, Secrets Manager
      secrets, KMS customer-managed keys, project IAM roles/policies,
      security groups, network interfaces, public IPv4 addresses
- [ ] KMS key(s) scheduled for deletion (7–30 day window) — noted, not an
      open item
- [ ] Cost tracker updated with actual destruction timestamps
- [ ] Final secret scan run before pushing teardown evidence
