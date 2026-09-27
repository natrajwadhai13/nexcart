variable "project_id" {
  description = "Google Cloud project ID"
  type        = string
}

variable "region" {
  description = "Google Cloud region"
  type        = string
  default     = "asia-south1"
}

variable "bucket_location" {
  description = "GCS bucket location"
  type        = string
  default     = "ASIA-SOUTH1"
}

variable "state_bucket_name" {
  description = "Globally unique GCS bucket name"
  type        = string
}

variable "kms_key_name" {
  description = "Optional Cloud KMS key resource name for bucket encryption"
  type        = string
  default     = ""
}
