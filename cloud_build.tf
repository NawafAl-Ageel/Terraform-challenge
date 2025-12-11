locals {
  image_name = "${var.region}-docker.pkg.dev/${var.project_id}/${local.artifact_repo}/webapp"
}

resource "google_cloudbuild_trigger" "github_docker_build" {
  count       = var.enable_cloudbuild_trigger ? 1 : 0
  name        = "webapp-build-push"
  description = "Build and push Docker image to Artifact Registry"

  github {
    owner = var.github_repo_owner
    name  = var.github_repo_name

    push {
      branch = var.github_branch
    }
  }

  substitutions = {
    "_IMAGE" = local.image_name
  }

  filename = "cloudbuild.yaml"

  depends_on = [google_project_service.required]
}

