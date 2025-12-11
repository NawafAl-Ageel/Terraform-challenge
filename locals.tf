locals {
  network_name          = "challenge-net"
  subnets = {
    mgmt = {
      cidr = "10.10.0.0/24"
    }
    restricted = {
      cidr            = "10.10.1.0/24"
      pods_range      = "10.20.0.0/16"
      services_range  = "10.30.0.0/20"
    }
  }

  artifact_repo = "webapp-repo"
  cluster_name  = "private-gke"
  db_instance   = "webapp-mysql"
  bastion_name  = "bastion-mgmt"
}

