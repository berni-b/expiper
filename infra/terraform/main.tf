locals {
  prefix = "expiper-${var.environment}"

  enable_apis = [
    "aiplatform.googleapis.com",
    "artifactregistry.googleapis.com",
    "bigquery.googleapis.com",
    "cloudbuild.googleapis.com",
    "compute.googleapis.com",
    "container.googleapis.com",
    "monitoring.googleapis.com",
    "storage.googleapis.com",
  ]
}

# -----------------------------------------------------
# Enable required GCP APIs
# -----------------------------------------------------
resource "google_project_service" "apis" {
  for_each = toset(local.enable_apis)

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# -----------------------------------------------------
# Networking
# -----------------------------------------------------
module "networking" {
  source = "./modules/networking"

  project_id  = var.project_id
  region      = var.region
  prefix      = local.prefix
  environment = var.environment

  depends_on = [google_project_service.apis]
}

# -----------------------------------------------------
# Storage — GCS buckets + BigQuery dataset
# -----------------------------------------------------
module "storage" {
  source = "./modules/storage"

  project_id  = var.project_id
  region      = var.region
  prefix      = local.prefix
  environment = var.environment

  depends_on = [google_project_service.apis]
}

# -----------------------------------------------------
# IAM — Service accounts & bindings
# -----------------------------------------------------
module "iam" {
  source = "./modules/iam"

  project_id        = var.project_id
  prefix            = local.prefix
  raw_bucket_name   = module.storage.raw_bucket_name
  artifacts_bucket_name = module.storage.artifacts_bucket_name
  pipeline_bucket_name  = module.storage.pipeline_bucket_name
  bigquery_dataset_id   = module.storage.bigquery_dataset_id
}

# -----------------------------------------------------
# GKE — Autopilot cluster for Kubeflow Pipelines
# -----------------------------------------------------
module "gke" {
  source = "./modules/gke"

  project_id = var.project_id
  region     = var.region
  prefix     = local.prefix

  network    = module.networking.network_id
  subnetwork = module.networking.subnetwork_id

  gke_service_account = module.iam.gke_service_account_email

  depends_on = [google_project_service.apis]
}

# -----------------------------------------------------
# Vertex AI — Metadata, Tensorboard, Endpoint
# -----------------------------------------------------
module "vertex_ai" {
  source = "./modules/vertex_ai"

  project_id  = var.project_id
  region      = var.region
  prefix      = local.prefix
  environment = var.environment
}

# -----------------------------------------------------
# Monitoring — Alerts & notification channels
# -----------------------------------------------------
module "monitoring" {
  source = "./modules/monitoring"

  project_id         = var.project_id
  prefix             = local.prefix
  notification_email = var.notification_email

  gke_cluster_name    = module.gke.cluster_name
  vertex_endpoint_id  = module.vertex_ai.endpoint_id
}

# -----------------------------------------------------
# CI/CD — Cloud Build + Artifact Registry
# -----------------------------------------------------
module "cicd" {
  source = "./modules/cicd"

  project_id  = var.project_id
  region      = var.region
  prefix      = local.prefix
  github_repo = var.github_repo

  pipeline_sa_email = module.iam.pipeline_sa_email

  depends_on = [google_project_service.apis]
}
