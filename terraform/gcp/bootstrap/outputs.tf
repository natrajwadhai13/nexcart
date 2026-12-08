output "state_bucket_name" {
  value = google_storage_bucket.tfstate.name
}

output "state_bucket_url" {
  value = google_storage_bucket.tfstate.url
}
