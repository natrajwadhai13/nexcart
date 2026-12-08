output "repository_urls" {
  value = {
    for name, repo in google_artifact_registry_repository.main :
    name => "${repo.location}-docker.pkg.dev/${repo.project}/${repo.name}"
  }
}
