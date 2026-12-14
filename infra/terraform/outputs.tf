output "raw_bucket_arn" { value = aws_s3_bucket.raw.arn }
output "curated_bucket_arn" { value = aws_s3_bucket.curated.arn }
output "lake_kms_key_arn" { value = aws_kms_key.lake.arn }
output "region" { value = var.aws_region }
