# -------------------------------------------------------
# Vertex AI Metadata Store
#   Backs Vertex Experiments (run/param/metric tracking)
#   and ML Metadata (artifact lineage, contexts).
# -------------------------------------------------------
resource "google_vertex_ai_metadata_store" "default" {
  provider      = google-beta
  project       = var.project_id
  region        = var.region
  name          = "${var.prefix}-metadata"
  description   = "Experiment tracking metadata for expiper"
}

# -------------------------------------------------------
# Vertex AI Tensorboard
#   Time-series visualisation for training runs.
# -------------------------------------------------------
resource "google_vertex_ai_tensorboard" "default" {
  provider     = google-beta
  project      = var.project_id
  region       = var.region
  display_name = "${var.prefix}-tensorboard"
  description  = "Training metrics dashboard for expiper"

  labels = {
    environment = var.environment
    managed_by  = "terraform"
  }
}

# -------------------------------------------------------
# Vertex AI Endpoint
#   Online prediction endpoint with traffic splitting
#   support for A/B deployments.
# -------------------------------------------------------
resource "google_vertex_ai_endpoint" "serving" {
  provider     = google-beta
  project      = var.project_id
  region       = var.region
  display_name = "${var.prefix}-serving"
  description  = "Online prediction endpoint for expiper models"

  labels = {
    environment = var.environment
    managed_by  = "terraform"
  }
}
