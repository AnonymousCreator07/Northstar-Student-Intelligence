# Build and operations runbook

## Prerequisites

- AWS account and approved region; a non-production account is strongly preferred.
- Terraform 1.6+ and AWS CLI v2; federated credentials with only the reviewed deployment permissions.
- Institution-approved data agreement, classification, retention policy, synthetic or de-identified data, and designated data steward.

## Local demo

Open `app/dashboard/index.html`. No build, credentials, external API, or real data is required. Validate responsive behavior at desktop and mobile widths. The export action downloads only the displayed fictional sample rows.

## Infrastructure starter

1. Review `infra/terraform/variables.tf` and `main.tf`; set unique bucket names and approved region.
2. Configure remote state in an encrypted, versioned, access-controlled state bucket with locking. Do not commit state or plan files.
3. Run `terraform init`, `terraform fmt -check`, `terraform validate`, and a security/IaC scanner in a disposable non-production account.
4. Inspect `terraform plan` and confirm KMS, public access blocks, retention, tags, and access policies before applying. The starter intentionally does not grant broad data access or deploy paid compute/database services.
5. Add reviewed IAM/Lake Formation policies, CloudTrail data events, account-level controls, and alerting before data arrives.

## Pipeline operations

Track each ingest run by source and delivery ID. Alert on stale watermark, checksum/count mismatch, duplicate rate, schema rejection rate, Glue failure, DLQ growth, and incomplete school/term coverage. Quarantine is not a place to silently repair source defects. Reprocess only from immutable inputs with a pinned transform version; write to a new run/version and compare counts before promotion.

## Incident and recovery

For data exposure or cross-school access, disable the affected identity/role immediately, preserve logs, rotate credentials/keys as appropriate, notify the security and privacy leads, and follow the approved incident plan. For pipeline failure, pause promotion, retain raw deliveries, inspect Glue and SQS run IDs, correct the mapping, and replay idempotently. For RDS failure, restore to a new endpoint from PITR, validate access scope and data watermark, then cut over. Conduct and record restore exercises on an approved schedule.

## Release gate

Production readiness requires approved threat model, data inventory, retention/deletion test, school-boundary authorization tests, accessibility review, operational ownership, budget alerts, recovery objectives, backup restore evidence, incident exercise, model review if applicable, and stakeholder signoff. Maintain a rollback plan and change log for every schema, policy, and model change.
