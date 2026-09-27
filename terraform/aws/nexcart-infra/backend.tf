# Enable after bootstrap creates the S3 state bucket.
# terraform {
#   backend "s3" {
#     bucket       = "REPLACE_ME"
#     key          = "nexcart/dev/terraform.tfstate"
#     region       = "ap-south-1"
#     use_lockfile = true
#     encrypt      = true
#   }
# }
