variable "project_id" {
  description = "GCP project ID"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "GCP deployment region"
  type        = string
  default     = "asia-south1"
}

variable "zone" {
  description = "GCP deployment zone"
  type        = string
  default     = "asia-south1-a"
}