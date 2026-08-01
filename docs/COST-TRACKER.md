# Cost Tracker

Live ledger of every billable resource created in this project. Updated
before creation, after creation, and after destruction of each resource.

## Tagging Convention

All taggable resources use:

```
Project       = secure-aws-webapp
Environment   = lab
Owner         = Nora
ManagedBy     = Terraform
Purpose       = portfolio
DeleteAfter   = YYYY-MM-DD
```

## Budget Guardrails

- Monthly budget: $5 (alerts at $1, $2 actual; $2 forecasted; $4, $5 actual)
- Zero-Spend Budget: active
- Cost Anomaly Detection: active
- Normal project usage target: under $2
- Emergency ceiling: $5 — at $4, stop creating resources and begin cleanup;
  at $5, destroy all temporary project resources immediately

## Resource Ledger

| Resource | Type | Region | Pricing Dimension | Est. Hourly | Est. Session | Est. Daily | Est. Credit Use | Created | Planned Destroy | Actual Destroy | Deletion Method | Deletion Verified | Dependents | Orphan Risk |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| _(none yet — no AWS resources have been created)_ | | | | | | | | | | | | | |

## Notes

- KMS customer-managed keys cannot be deleted immediately — scheduled
  deletion has a 7–30 day minimum wait, during which a small prorated cost
  continues to accrue. This is documented per-key when created, not treated
  as an anomaly.
