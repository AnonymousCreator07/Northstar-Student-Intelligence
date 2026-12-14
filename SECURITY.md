# Security policy

## Scope

This repository is a portfolio reference project and is not currently a production service. Security reports are welcome for its code, infrastructure examples, documentation, and demo behavior.

## Reporting

Until a private security reporting channel is configured, contact the repository owner privately through the contact method on their GitHub profile. Do not include student data, credentials, or exploit details in public issues.

## Sensitive-data rule

Never submit real education records, names, identifiers, secrets, AWS account details, Terraform state, or private query results. Use synthetic data only. If such information is found in a commit, treat it as exposed: revoke/rotate credentials and follow the institution's incident process; deleting the file in a later commit does not remove it from Git history.

## Deployment boundary

The included Terraform and workflows are starters. Review identity trust, bucket policy, KMS policy, retention, logs, network controls, backups, and tenant isolation for the target organization before any deployment.
