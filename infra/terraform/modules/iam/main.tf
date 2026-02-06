# -------------------------------------------------------
# Service account — Kubeflow pipeline execution
# -------------------------------------------------------
resource "google_service_account" "pipeline" {
  account_id   = "${var.prefix}-pipeline-sa"
  project      = var.project_id
  display_name = "Expiper Pipeline Runner"
  description  = "Runs Kubeflow pipelines and submits Vertex AI jobs"
}

# -------------------------------------------------------
# Service account — Vertex AI training jobs
# -------------------------------------------------------
resource "google_service_account" "training" {
  account_id   = "${var.prefix}-training-sa"
  project      = var.project_id
  display_name = "Expiper Training Worker"
  description  = "Executes Vertex AI custom training jobs"
}

# -------------------------------------------------------
# Service account — GKE workload identity for nodes
# -------------------------------------------------------
resource "google_service_account" "gke" {
  account_id   = "${var.prefix}-gke-sa"
  project      = var.project_id
  display_name = "Expiper GKE Node SA"
  description  = "Node-level SA for GKE Autopilot cluster"
}

# -------------------------------------------------------
# Project-level IAM for pipeline SA
# -------------------------------------------------------
resource "google_project_iam_member" "pipeline_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.pipeline.email}"
}

resource "google_project_iam_member" "pipeline_bq_editor" {
  project = var.project_id
  role    = "roles/bigquery.dataEditor"
  member  = "serviceAccount:${google_service_account.pipeline.email}"
}

resource "google_project_iam_member" "pipeline_bq_job_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.pipeline.email}"
}

# -------------------------------------------------------
# Project-level IAM for training SA
# -------------------------------------------------------
resource "google_project_iam_member" "training_vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.training.email}"
}

resource "google_project_iam_member" "training_log_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.training.email}"
}

resource "google_project_iam_member" "training_metric_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.training.email}"
}

# -------------------------------------------------------
# GKE SA — minimal node permissions
# -------------------------------------------------------
resource "google_project_iam_member" "gke_log_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.gke.email}"
}

resource "google_project_iam_member" "gke_metric_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.gke.email}"
}

resource "google_project_iam_member" "gke_artifact_reader" {
  project = var.project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:${google_service_account.gke.email}"
}

# -------------------------------------------------------
# Bucket-level IAM
# -------------------------------------------------------
resource "google_storage_bucket_iam_member" "pipeline_raw_reader" {
  bucket = var.raw_bucket_name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.pipeline.email}"
}

resource "google_storage_bucket_iam_member" "pipeline_artifacts_admin" {
  bucket = var.artifacts_bucket_name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.pipeline.email}"
}

resource "google_storage_bucket_iam_member" "pipeline_root_admin" {
  bucket = var.pipeline_bucket_name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.pipeline.email}"
}

resource "google_storage_bucket_iam_member" "training_raw_reader" {
  bucket = var.raw_bucket_name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.training.email}"
}

resource "google_storage_bucket_iam_member" "training_artifacts_admin" {
  bucket = var.artifacts_bucket_name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.training.email}"
}

# -------------------------------------------------------
# Allow pipeline SA to impersonate training SA (for
# submitting Vertex AI custom jobs)
# -------------------------------------------------------
resource "google_service_account_iam_member" "pipeline_acts_as_training" {
  service_account_id = google_service_account.training.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.pipeline.email}"
}
