resource "google_compute_network" "vpc" {
  name                    = local.network_name
  auto_create_subnetworks = false
  project                 = var.project_id
  depends_on              = [google_project_service.required]
}

resource "google_compute_subnetwork" "mgmt" {
  name          = "${local.network_name}-mgmt"
  ip_cidr_range = local.subnets.mgmt.cidr
  region        = var.region
  network       = google_compute_network.vpc.id
  purpose       = "PRIVATE"
  role          = "ACTIVE"
}

resource "google_compute_subnetwork" "restricted" {
  name          = "${local.network_name}-restricted"
  ip_cidr_range = local.subnets.restricted.cidr
  region        = var.region
  network       = google_compute_network.vpc.id

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = local.subnets.restricted.pods_range
  }

  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = local.subnets.restricted.services_range
  }
}

resource "google_compute_router" "router" {
  name    = "${local.network_name}-router"
  region  = var.region
  network = google_compute_network.vpc.id
}

resource "google_compute_router_nat" "nat" {
  name                               = "${local.network_name}-nat"
  router                             = google_compute_router.router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

resource "google_compute_global_address" "private_service_connect" {
  name          = "${local.network_name}-psc"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.vpc.id
}

resource "google_service_networking_connection" "private_vpc_connection" {
  network                 = google_compute_network.vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_service_connect.name]

  depends_on = [
    google_project_service.required,
    time_sleep.wait_for_servicenetworking,
    google_compute_global_address.private_service_connect,
  ]
}

resource "google_compute_firewall" "allow_iap_ssh" {
  name    = "${local.network_name}-allow-iap-ssh"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = [var.bastion_ssh_source_cidr]
  target_tags   = ["bastion"]
}

resource "google_compute_firewall" "allow_internal" {
  name    = "${local.network_name}-allow-internal"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "icmp"
  }

  source_ranges = [
    local.subnets.mgmt.cidr,
    local.subnets.restricted.cidr,
    local.subnets.restricted.pods_range,
    local.subnets.restricted.services_range,
  ]
}

