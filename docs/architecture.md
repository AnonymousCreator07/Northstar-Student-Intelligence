# Architecture and engineering design

## Data flow

### 1. Sources and ingestion

Use a source-specific adapter for SIS exports (CSV/JSON), attendance feeds, LMS grade events, or approved APIs. Prefer private connectivity and managed credentials; use AWS Transfer Family for managed SFTP and API Gateway/Lambda for authenticated APIs. Each delivery has an immutable source ID, schema version, received timestamp, source watermark, record count, checksum, and ingestion run ID. Idempotency is based on delivery ID plus source record key. Do not ingest free text or sensitive fields without a documented use case.

### 2. S3 lake zones

- `raw/`: immutable source payloads, narrowly permissioned, versioned, short retention.
- `quarantine/`: invalid records and machine-readable reason codes, access restricted to stewards.
- `curated/`: validated, minimized, pseudonymized Parquet, partitioned by school/year/term and event date as appropriate.
- `products/`: reviewed aggregates and model outputs intended for BI/API consumption.
- `athena-results/`: encrypted, isolated query output with short lifecycle.

Use SSE-KMS keys scoped by data classification, TLS-only bucket policies, S3 Block Public Access, CloudTrail data events for sensitive buckets, access logging, and explicit lifecycle/retention rules. Keep identifiers and re-identification mapping in a separate restricted service and key boundary. Avoid partitioning on student identifiers.

### 3. Orchestration and transformation

S3 ObjectCreated events route through EventBridge to SQS, which buffers bursts and supports retries/DLQ. Glue Workflow starts a Glue Spark job. The job validates the contract, normalizes grades and attendance, de-duplicates by stable source keys, resolves school/term dimensions, pseudonymizes student references, writes curated Parquet, and emits run metrics. Glue Data Catalog stores schemas and partitions. Schema changes are reviewed and versioned; incompatible records are quarantined rather than silently coerced.

### 4. Query and serving

Athena accesses curated objects through Lake Formation grants, governed workgroups, enforced result encryption, bytes-scanned limits, and query audit logs. RDS PostgreSQL stores only the operational projection needed for authenticated APIs. It runs in private subnets with no public address; Lambda connects through RDS Proxy, using Secrets Manager rotation and IAM database authentication where supported. RDS is not the lake and is not exposed to browsers.

### 5. BI and product

QuickSight consumes approved aggregates, preferably through Athena, with capacity/caching chosen to match usage. Separate author, reader, and service roles; enforce dataset-level permissions and row-level rules tied to verified school identity. Disable unneeded exports. The application uses Cognito/OIDC, API Gateway, Lambda, and a CDN for static assets. Every API operation checks tenant, role, and school scope server-side. Front-end filters are never authorization.

## Security and reliability controls

- Account separation for production, non-production, and security/log archive; AWS Organizations SCPs and centralized CloudTrail/Config/Security Hub where available.
- Least-privilege IAM roles; no long-lived access keys in CI; OIDC workload federation; permission boundaries for deployment roles.
- KMS rotation and key policy review; secrets in Secrets Manager; TLS in transit; private subnets, VPC endpoints, egress controls, and WAF where public endpoints exist.
- CloudWatch metrics/alarms for freshness, row counts, rejects, Glue duration, queue age, Athena scan volume, API errors, RDS saturation, and prediction drift.
- SQS retries/DLQ, idempotent jobs, S3 versioning, RDS automated backups/PITR, tested restore procedures, and replayable source deliveries.
- CI: formatting/static checks, unit and contract tests, dependency scanning, IaC scanning, plan review, signed artifacts, staged deployment, rollback.
- Operational targets to tune with the institution: daily data freshness by a stated local time; pipeline success ≥99%; API p95 latency <500 ms; recovery objectives explicitly approved per dataset.

## Analytics definitions

Definitions must be approved by academic and data owners. GPA uses the institution's grading policy and excludes withdrawn/incomplete courses as specified. Attendance numerator/denominator follow the district's official calendar and excused absence policy. Risk rules are transparent, reviewed by educators, and versioned. The examples in `data/sql/` are illustrative only.

## Scale and cost levers

Parquet, compression, projection, partition pruning, and Athena scan limits keep query costs predictable. Compact small files on a schedule; avoid excessive partitions. Glue worker sizing follows measured volume. S3 lifecycle transitions reflect approved retention and retrieval needs. RDS size, Multi-AZ, backups, and Proxy are selected against availability targets. QuickSight licensing/capacity and refresh schedules are validated against audience size. Add a cost allocation tag (`Project`, `Environment`, `DataClass`, `Owner`) and AWS Budgets alerts. Never disable backups or logs solely to reduce demo spend.

## Prediction maturity path

Start with transparent, non-predictive descriptive indicators and educator-defined rules. If prediction is justified, define the target and intervention window with educators, assess historical label leakage and missingness, use temporal and school-held-out validation, measure calibration and subgroup error, document limitations, and review with affected stakeholders. Store model version, feature snapshot, score timestamp, explanations, and outcome. Monitor drift and intervention impact; retrain only after review. Provide human review, appeal/correction paths, and an off switch. Do not use sensitive attributes as proxies or make consequential decisions from a score.
