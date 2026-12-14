# Privacy, governance, and responsible use

This project is designed around education-record sensitivity. It is not legal advice or a compliance certification. FERPA applicability, school-official exceptions, state student privacy laws, contracts, breach duties, retention, and cross-border restrictions require review by the institution's privacy and legal teams.

## Minimum necessary data

Maintain a data inventory with owner, purpose, source, classification, lawful authority/contract, retention, recipients, and deletion route. Ingest only fields needed for a documented question. Prefer aggregate cohort analysis. Use random, scoped pseudonymous identifiers for analytical joins; treat pseudonymized data as sensitive because it can be re-identified. Keep direct identifiers and mapping tables out of the analytics account and BI datasets.

## Access model

Map authenticated identities to explicit school and role claims. Roles can include district analyst (approved cross-school aggregates), school leader (assigned school), teacher (assigned classes/students only), data steward, and platform operator. Validate scope on every server request and query; deny by default. Use separate break-glass access with time-bound approval, MFA, alerting, and post-use review. Log purpose, actor, dataset, scope, and action without copying student values into logs.

## Retention and deletion

Set per-source retention with records owners and legal counsel. Make deletion executable across raw versions, curated tables, caches, RDS replicas/backups according to documented policy, BI extracts, and model features. S3 lifecycle expiration is not a complete deletion workflow where versions, replicas, legal holds, or backups exist. Retain audit events under a separate approved schedule.

## Data quality and fairness

Monitor completeness, validity, freshness, uniqueness, referential integrity, school/term coverage, unexpected distributions, and late corrections. Publish known data limitations and correction procedures. Test access boundaries with synthetic users from multiple schools. Evaluate errors and missingness by relevant groups only when lawful, necessary, sufficiently sized, and governed. Suppress small cells using an approved threshold to reduce re-identification risk.

## Prediction safeguards

Prediction is optional. A score can reflect data availability and structural inequity rather than student capability. Require documented intended use, educator oversight, local validation, subgroup evaluation, calibrated thresholds, explanation, correction/appeal path, and monitoring of outcomes and interventions. Do not automate placement, discipline, eligibility, or other high-impact decisions. Avoid stigmatizing labels in user interfaces; communicate support needs and uncertainty.

## Incident response

Prepare a student-data incident playbook: contain affected roles/keys; preserve CloudTrail and application evidence; identify impacted schools, records, replicas, extracts, and exports; notify institutional privacy/security leads promptly; follow contractual and statutory notification decisions; rotate credentials; restore from validated backups; document corrective actions. Run tabletop exercises before launch.
