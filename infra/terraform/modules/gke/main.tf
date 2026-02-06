# -------------------------------------------------------
# GKE Autopilot cluster for Kubeflow Pipelines
# -------------------------------------------------------
resource "google_container_cluster" "kubeflow" {
  provider = google-beta

  name     = "${var.prefix}-kubeflow"
  project  = var.project_id
  location = var.region

  # Autopilot mode — Google manages node pools
  enable_autopilot = true

  network    = var.network
  subnetwork = var.subnetwork

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = "172.16.0.0/28"
  }

  release_channel {
    channel = "REGULAR"
  }

  cluster_autoscaling {
    auto_provisioning_defaults {
      service_account = var.gke_service_account
      oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]
    }
  }

  deletion_protection = false
}
