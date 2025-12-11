output "vpc" {
  value = google_compute_network.vpc.name
}

output "bastion_internal_ip" {
  value = google_compute_instance.bastion.network_interface[0].network_ip
}

output "gke_cluster_name" {
  value = google_container_cluster.primary.name
}

output "artifact_repo" {
  value = google_artifact_registry_repository.docker_repo.repository_id
}

output "cloudsql_connection_name" {
  value = google_sql_database_instance.mysql.connection_name
}

output "cloudsql_private_ip" {
  value = google_sql_database_instance.mysql.private_ip_address
}

output "webapp_static_ip" {
  value = google_compute_global_address.webapp_ip.address
}

