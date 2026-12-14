variable "aws_region" {
  type        = string
  description = "Approved AWS region for student data."
}
variable "environment" {
  type    = string
  default = "dev"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}
variable "raw_bucket_name" {
  type        = string
  description = "Globally unique raw data bucket name."
}
variable "curated_bucket_name" {
  type        = string
  description = "Globally unique curated data bucket name."
}
variable "log_bucket_name" {
  type        = string
  description = "Globally unique access log bucket name."
}
variable "raw_retention_days" {
  type        = number
  default     = 90
  description = "Approved raw data retention; confirm with records owner."
}
variable "curated_retention_days" {
  type        = number
  default     = 730
  description = "Approved curated data retention; confirm with records owner."
}
