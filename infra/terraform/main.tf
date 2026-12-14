data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

resource "aws_kms_key" "lake" {
  description             = "Northstar ${var.environment} data lake encryption"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  lifecycle { prevent_destroy = true }
}
resource "aws_kms_alias" "lake" {
  name          = "alias/northstar-${var.environment}-lake"
  target_key_id = aws_kms_key.lake.key_id
}

resource "aws_s3_bucket" "raw" {
  bucket        = var.raw_bucket_name
  force_destroy = false
}
resource "aws_s3_bucket" "curated" {
  bucket        = var.curated_bucket_name
  force_destroy = false
}
resource "aws_s3_bucket" "logs" {
  bucket        = var.log_bucket_name
  force_destroy = false
}

resource "aws_s3_bucket_versioning" "raw" {
  bucket = aws_s3_bucket.raw.id
  versioning_configuration { status = "Enabled" }
}
resource "aws_s3_bucket_versioning" "curated" {
  bucket = aws_s3_bucket.curated.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "lake" {
  for_each = { raw = aws_s3_bucket.raw.id, curated = aws_s3_bucket.curated.id, logs = aws_s3_bucket.logs.id }
  bucket = each.value
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.lake.arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "all" {
  for_each                = { raw = aws_s3_bucket.raw.id, curated = aws_s3_bucket.curated.id, logs = aws_s3_bucket.logs.id }
  bucket                  = each.value
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "all" {
  for_each = { raw = aws_s3_bucket.raw.id, curated = aws_s3_bucket.curated.id, logs = aws_s3_bucket.logs.id }
  bucket = each.value
  rule { object_ownership = "BucketOwnerEnforced" }
}

resource "aws_s3_bucket_lifecycle_configuration" "raw" {
  bucket = aws_s3_bucket.raw.id
  rule {
    id     = "approved-raw-retention"
    status = "Enabled"
    filter { prefix = "" }
    expiration { days = var.raw_retention_days }
    noncurrent_version_expiration { noncurrent_days = 30 }
  }
  depends_on = [aws_s3_bucket_versioning.raw]
}
resource "aws_s3_bucket_lifecycle_configuration" "curated" {
  bucket = aws_s3_bucket.curated.id
  rule {
    id     = "approved-curated-retention"
    status = "Enabled"
    filter { prefix = "" }
    expiration { days = var.curated_retention_days }
    noncurrent_version_expiration { noncurrent_days = 90 }
  }
  depends_on = [aws_s3_bucket_versioning.curated]
}

# TLS-only policy. Workload-specific identity grants are intentionally separate.
resource "aws_s3_bucket_policy" "tls_only" {
  for_each = { raw = aws_s3_bucket.raw.id, curated = aws_s3_bucket.curated.id, logs = aws_s3_bucket.logs.id }
  bucket = each.value
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "DenyInsecureTransport"
      Effect    = "Deny"
      Principal = "*"
      Action    = "s3:*"
      Resource  = [
        "arn:${data.aws_partition.current.partition}:s3:::${each.value}",
        "arn:${data.aws_partition.current.partition}:s3:::${each.value}/*"
      ]
      Condition = { Bool = { "aws:SecureTransport" = "false" } }
    }]
  })
}
