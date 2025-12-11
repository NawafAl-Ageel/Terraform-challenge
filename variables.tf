variable "project_id" {
  description = "GCP project ID"
  type        = string
  default     = "mc-nawaf-ag-sandbox1"
}

variable "region" {
  description = "Default region for resources"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Default zone"
  type        = string
  default     = "us-central1-a"
}

variable "credentials_file" {
  description = "Path to the service account JSON key"
  type        = string
  default     = "keys.json"
}

variable "bastion_machine_type" {
  description = "Machine type for bastion host"
  type        = string
  default     = "e2-medium"
}

variable "bastion_ssh_source_cidr" {
  description = "CIDR allowed to SSH via IAP to bastion"
  type        = string
  default     = "35.235.240.0/20" # IAP tunnel range
}

variable "owner_email" {
  description = "Email to grant access"
  type        = string
  default     = "omar.alramahi@devoteam.com"
}

variable "db_name" {
  description = "CloudSQL database name"
  type        = string
  default     = "nawafSQL"
}

variable "db_user" {
  description = "CloudSQL username"
  type        = string
  default     = "nawaf"
}

variable "db_password" {
  description = "CloudSQL password (mark sensitive)"
  type        = string
  default     = "4918118Na"
  sensitive   = true
}

variable "github_repo_owner" {
  description = "GitHub repo owner for Cloud Build trigger"
  type        = string
  default     = "AHdevoteam"
}

variable "github_repo_name" {
  description = "GitHub repo name"
  type        = string
  default     = "simple-webapp-mysql"
}

variable "github_branch" {
  description = "Branch to trigger builds"
  type        = string
  default     = "main"
}

variable "enable_cloudbuild_trigger" {
  description = "Create Cloud Build trigger for GitHub"
  type        = bool
  default     = false
}

variable "node_machine_type" {
  description = "GKE node machine type"
  type        = string
  default     = "e2-standard-4"
}

variable "node_min_count" {
  description = "GKE node pool min size"
  type        = number
  default     = 1
}

variable "node_max_count" {
  description = "GKE node pool max size"
  type        = number
  default     = 3
}

