locals {
  lifecycle_rules = var.environment == "prod" ? [] : [
    {
      action    = { type = "Delete" }
      condition = { age = 90 }
    }
  ]
}

# -------------------------------------------------------
# GCS — Raw data ingestion bucket
# -------------------------------------------------------
resource "google_storage_bucket" "raw" {
  name     = "${var.prefix}-raw-data"
  project  = var.project_id
  location = var.region

  uniform_bucket_level_access = true
  force_destroy               = var.environment != "prod"

  versioning {
    enabled = true
  }

  dynamic "lifecycle_rule" {
    for_each = local.lifecycle_rules
    content {
      action {
        type = lifecycle_rule.value.action.type
      }
      condition {
        age = lifecycle_rule.value.condition.age
      }
    }
  }
}

# -------------------------------------------------------
# GCS — Model artifacts bucket
# -------------------------------------------------------
resource "google_storage_bucket" "artifacts" {
  name     = "${var.prefix}-artifacts"
  project  = var.project_id
  location = var.region

  uniform_bucket_level_access = true
  force_destroy               = var.environment != "prod"

  versioning {
    enabled = true
  }
}

# -------------------------------------------------------
# GCS — Kubeflow pipeline root bucket
# -------------------------------------------------------
resource "google_storage_bucket" "pipeline_root" {
  name     = "${var.prefix}-pipeline-root"
  project  = var.project_id
  location = var.region

  uniform_bucket_level_access = true
  force_destroy               = var.environment != "prod"

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      age = 30
    }
  }
}

# -------------------------------------------------------
# BigQuery — Feature store / structured data
# -------------------------------------------------------
resource "google_bigquery_dataset" "features" {
  dataset_id  = replace("${var.prefix}_features", "-", "_")
  project     = var.project_id
  location    = var.region
  description = "Feature store and structured training data for expiper"

  delete_contents_on_destroy = var.environment != "prod"

  labels = {
    environment = var.environment
    managed_by  = "terraform"
  }
}
