provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "NexCart"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}
