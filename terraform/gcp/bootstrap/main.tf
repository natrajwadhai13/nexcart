resource "google_storage_bucket" "tfstate" {
  name                        = var.state_bucket_name
  project                     = var.project_id
  location                    = var.bucket_location
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false

  versioning {
    enabled = true
  }

  encryption {
    default_kms_key_name = var.kms_key_name != "" ? var.kms_key_name : null
  }

  labels = {
    project   = "nexcart"
    purpose   = "terraform-state"
    managedby = "terraform"
  }
}
