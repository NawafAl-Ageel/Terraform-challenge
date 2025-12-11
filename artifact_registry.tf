resource "google_artifact_registry_repository" "docker_repo" {
  location      = var.region
  repository_id = local.artifact_repo
  description   = "Docker images for simple webapp"
  format        = "DOCKER"

  depends_on = [google_project_service.required]
}

