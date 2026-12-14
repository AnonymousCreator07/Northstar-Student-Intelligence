# Optional GitHub Actions deployment to AWS

The `Deploy dashboard demo to AWS` workflow is manual-only. It publishes the static dashboard in `app/dashboard/` to an S3 bucket and invalidates `/index.html` in CloudFront. It does not deploy the data platform or send student data.

## Required setup

1. Create the S3 website origin and CloudFront distribution using your reviewed infrastructure code. Keep the bucket private and use CloudFront Origin Access Control; do not enable public S3 access.
2. Create an IAM role for GitHub Actions with an OIDC trust policy restricted to the exact repository and the `demo` GitHub environment. Do not use long-lived AWS access keys.
3. Limit the role to `s3:ListBucket`/`s3:PutObject`/`s3:DeleteObject` on only the demo bucket and `cloudfront:CreateInvalidation` on only the selected distribution. Scope resource ARNs and conditions tightly.
4. In repository **Settings → Environments**, create `demo` and add required reviewers if desired. Add these environment variables:

   - `AWS_ROLE_ARN` — deployment role ARN
   - `AWS_REGION` — approved deployment region
   - `DEMO_BUCKET` — static site origin bucket name
   - `CLOUDFRONT_DISTRIBUTION_ID` — target distribution ID

5. Review the workflow and role trust conditions, then run it from **Actions → Deploy dashboard demo to AWS → Run workflow**.

The workflow uses official GitHub-hosted runners and GitHub's OIDC identity federation. Pin third-party actions to reviewed full commit SHAs under the target organization's supply-chain policy. This workflow is for the fictional static demo only; never publish identifiable education records or private analytics exports to a public website.
