<div align="center">

# Northstar Student Intelligence

### A cloud-native analytics reference architecture for student outcomes

**AWS · Data engineering · Analytics · Responsible AI**

[Architecture](docs/architecture.md) · [Privacy & governance](docs/privacy-and-governance.md) · [Runbook](docs/runbook.md) · [Dashboard demo](app/dashboard/index.html)

</div>

---

Northstar demonstrates how an education analytics platform can bring academic outcomes, attendance, and early-support indicators into one governed workflow. It pairs a polished, locally runnable dashboard with an AWS-centered lakehouse and application blueprint.

> **Demo only.** Dashboard metrics and student rows are fictional. The AWS files are reference implementations and have not been deployed or certified for production. Do not use real student records with this repository.

## Product preview

Open [`app/dashboard/index.html`](app/dashboard/index.html) directly in a modern browser. No build step, account, API, or cloud credentials are needed. The dashboard adapts to mobile, has interactive term and navigation controls, and exports the fictional review table as CSV.

## Why this project stands out

- **AWS is central to the design:** S3 zones, Glue ETL, Glue Data Catalog, Athena, Lake Formation, RDS PostgreSQL, Cognito, API Gateway, Lambda, QuickSight, KMS, CloudWatch, and CloudTrail have explicit roles in the data path.
- **Analytics is reproducible:** schema contracts, partitioned Parquet guidance, example SQL, immutable source deliveries, run IDs, and quarantine handling establish a traceable pipeline.
- **Student data receives careful treatment:** pseudonymous analytical keys, school-scoped access, minimum-necessary collection, retention, audit, and deletion are part of the architecture.
- **Prediction is governed:** early warning is framed as human-reviewed support, with validation, fairness checks, explanations, and no automated consequential decisions.
- **Operations are documented:** deployment order, observability, resilience, cost levers, release gates, and incident response are included.

## Architecture at a glance

```mermaid
flowchart LR
  SIS[Approved SIS / LMS feeds] --> ING[Transfer Family / API Gateway / Lambda]
  ING --> RAW[(S3 raw · KMS · versioned)]
  RAW --> Q[SQS + EventBridge]
  Q --> GLUE[Glue validation + Spark ETL]
  GLUE --> BAD[(Restricted quarantine)]
  GLUE --> CUR[(S3 curated · Parquet)]
  CUR --> CAT[Glue Catalog + Lake Formation]
  CAT --> ATH[Athena]
  CAT --> BI[QuickSight · governed aggregates]
  GLUE --> RDS[(Private RDS PostgreSQL)]
  WEB[Web app · CloudFront] --> COG[Cognito]
  WEB --> API[API Gateway + Lambda]
  API --> RDS
  CUR --> ML[Optional reviewed prediction workflow]
  ML --> CUR
  API --> OBS[CloudWatch + CloudTrail]
```

S3 is the analytical system of record. RDS serves the minimum operational projection to authenticated APIs. The browser never connects directly to RDS or Athena. Front-end filters do not provide authorization: the API and data layer enforce verified role and school scope.

## Repository layout

```text
app/dashboard/              Static interactive product demo
data/contracts/             Versioned source data contract
data/glue/                  AWS Glue PySpark ETL reference
data/sample/                Small, synthetic input sample
data/sql/                   PostgreSQL serving schema and Athena examples
docs/                       Architecture, governance, runbook, ADRs
infra/terraform/            Encrypted S3 lake foundation starter
.github/                    Contribution templates and workflows
```

## AWS implementation path

1. Set up separate non-production and production AWS accounts, approved region, budgets, identity federation, and security logging.
2. Confirm data classification, approved purpose, contracts, retention, records owner, and jurisdiction before any real data enters the system.
3. Review and configure `infra/terraform/`; use encrypted remote state, inspect plans, and deploy the S3 foundation in non-production.
4. Add narrow IAM/Lake Formation grants, CloudTrail data events, network boundaries, CI federation, and alarms.
5. Configure source-specific ingestion. Preserve immutable deliveries, checksums, schema versions, watermarks, and run IDs.
6. Run Glue contract validation and transformation. Quarantine failures; tokenize identifiers with a managed secret and keep any identity mapping separately restricted.
7. Catalog curated Parquet and use governed Athena workgroups with encrypted results and scan limits.
8. Deploy private RDS for the API projection, then Cognito, API Gateway/Lambda authorization, and the web application.
9. Publish only approved QuickSight datasets with verified school-scoped access.
10. Complete privacy, security, accessibility, recovery, deletion, fairness, and incident-response release gates before production.

The detailed steps and operational boundaries are in the [runbook](docs/runbook.md). The repository includes an optional **manual** GitHub Actions workflow for deploying the static demo to S3 and invalidating CloudFront; it requires explicitly configured repository variables and an AWS OIDC role. See the [deployment setup guide](docs/deployment-github-oidc.md).

## Local development

The dashboard is intentionally dependency-free. Edit `app/dashboard/index.html` and reopen it in your browser. AWS examples require AWS Glue/Athena/RDS and are not run by the local dashboard.

## Security and responsible use

See [privacy and governance](docs/privacy-and-governance.md) and the [architecture](docs/architecture.md). This project is not legal advice, a compliance certification, or a substitute for institutional review. Use synthetic data for development. Do not put secrets, account IDs, student records, Terraform state, or query results in Git.

## Roadmap

- [ ] Add source-specific SIS/LMS adapters and signed delivery manifests.
- [ ] Implement production tokenization, identity mapping, and deletion orchestration.
- [ ] Add full IAM, Lake Formation, network, logging, alert, and backup modules.
- [ ] Build Cognito-authenticated API and tenant-isolation integration tests.
- [ ] Add institution-approved model evaluation and monitoring only if justified.
- [ ] Publish an architecture diagram and sanitized deployment walkthrough.

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) and the architecture decision records under [`docs/adr/`](docs/adr/). Changes to data definitions, access boundaries, retention, or prediction behavior need explicit owner review.

## License

No license has been assigned yet. All rights remain with the copyright holder until a license is added.
