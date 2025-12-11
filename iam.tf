resource "google_project_iam_member" "owner_access" {
  project = var.project_id
  role    = "roles/owner"
  member  = "user:${var.owner_email}"
}

