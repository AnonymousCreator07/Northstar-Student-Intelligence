# ADR 001: Separate analytical lake from operational serving store

**Status:** Accepted for reference architecture

**Decision:** Keep immutable source and analytical history in encrypted S3; query curated Parquet through Athena; maintain only the minimum API projection in private RDS PostgreSQL.

**Reasoning:** The lake supports flexible, auditable, lower-cost historical analysis. RDS supports relational application reads with predictable access patterns. The split prevents dashboard/API traffic from coupling to ad hoc analytics and gives each store distinct retention, access, and recovery controls.

**Trade-offs:** Duplicate projections require reconciliation, schema ownership, and deletion orchestration. The ETL pipeline must make loads idempotent and publish freshness/watermark status.
