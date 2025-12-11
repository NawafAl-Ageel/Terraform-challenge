# Static IP for HTTP Load Balancer
resource "google_compute_global_address" "webapp_ip" {
  name = "webapp-ip"
}

