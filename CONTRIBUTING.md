# Contributing

Thanks for helping improve Northstar. Keep contributions focused, documented, and safe for a student-data context.

## Before opening a change

- Use synthetic or properly de-identified examples only. Never commit student records, credentials, account identifiers, Terraform state, or query output.
- Read the [architecture](docs/architecture.md), [privacy and governance guide](docs/privacy-and-governance.md), and relevant ADRs.
- Explain the user need, design choice, data impact, security implications, and operational changes.
- Preserve the separation between the analytical lake and the application-serving database.
- Keep authorization server-side and tenant/school scoped. Never rely on a UI filter to enforce access.
- Update contracts and SQL when changing data definitions; document compatible and breaking changes.
- Do not add a prediction or risk feature without intended-use limits, educator oversight, validation, and a correction path.

## Pull request checklist

- [ ] Documentation and diagrams reflect the change.
- [ ] No sensitive data, secrets, or generated build/state artifacts are included.
- [ ] Access, retention, deletion, and audit impacts have been considered.
- [ ] Static checks and relevant validation have been run and their results summarized.
- [ ] Breaking changes and migration/rollback steps are described.

## Reporting security issues

Do not open a public issue containing exploitable details or sensitive data. Follow the private reporting route configured by the repository owner. See [SECURITY.md](SECURITY.md).
