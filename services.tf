resource "google_project_service" "required" {
  for_each = toset([
    "compute.googleapis.com",
    "container.googleapis.com",
    "servicenetworking.googleapis.com",
    "sqladmin.googleapis.com",
    "artifactregistry.googleapis.com",
    "cloudbuild.googleapis.com",
    "iam.googleapis.com",
    "iap.googleapis.com",
  ])

  project = var.project_id
  service = each.value

  disable_dependent_services = false
}

# Wait for Service Networking API to fully propagate before creating peering
resource "time_sleep" "wait_for_servicenetworking" {
  depends_on = [google_project_service.required]
  
  create_duration = "60s"
}

