# Project scope and delivery status

## Included in this repository

- Static responsive dashboard demo with fictional metrics and client-side CSV export.
- AWS target architecture, delivery sequence, operational guidance, governance, and two architecture decision records.
- Terraform starter for a KMS key and encrypted/versioned S3 raw and curated buckets with public access blocks, TLS-only bucket policies, and configurable lifecycle expiration.
- Glue Spark ETL reference that validates basic types/ranges, de-duplicates, tokenizes identifiers using a Secrets Manager HMAC secret, writes Parquet, and routes rejects to quarantine.
- PostgreSQL serving schema, row-level security example, Athena query examples, data contract, and synthetic sample rows.
- GitHub workflows for Terraform formatting/validation and manual static dashboard deployment via AWS OIDC.

## Not implemented or verified as a production service

- No AWS resources have been deployed; no live SIS/LMS integration, API, Cognito pool, RDS instance, QuickSight account, Lake Formation grants, model endpoint, or monitoring stack is provisioned.
- Terraform is a foundation example, not a complete environment: configure account-level policies, bucket logging/CloudTrail, IAM, network, Lake Formation, state backend, backup, alerting, recovery, and account separation.
- ETL requires production token lifecycle, schema evolution, safe idempotent writes/upserts, data reconciliation, stronger validation, run metrics, and a reviewed quarantine retention policy.
- No automated risk model is included; sample early-warning indicators are fictional dashboard content.
- The project has not been audited for FERPA or other jurisdictional requirements, accessibility conformance, or security certification.

## Recommended next engineering increments

1. Add Terraform remote-state bootstrap and environment/account composition with CI plan review.
2. Add source adapters, signed manifests, Glue workflow triggers, DLQs, job bookmarks, idempotent compaction, and catalog table definitions.
3. Implement identity mapping/tokenization and deletion orchestration with key rotation procedures.
4. Build authenticated API services with school-scoped authorization and integration coverage for cross-tenant denial.
5. Add QuickSight templates and role-bound dataset permissions after identity propagation is validated.
6. Define operations SLOs, dashboards, alarms, backups/restores, incident exercises, and cost budgets.
