# Configure after the bootstrap GCS bucket has been created.
#
# terraform {
#   backend "gcs" {
#     bucket = "YOUR-REAL-TERRAFORM-STATE-BUCKET"
#     prefix = "nexcart/dev"
#   }
# }
#
# Use a different prefix for staging and prod:
#   nexcart/staging
#   nexcart/prod
#
# Backend configuration is initialized before normal Terraform variables,
# so do not use var.environment inside this block.
