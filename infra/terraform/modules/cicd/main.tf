# -------------------------------------------------------
# Artifact Registry — Docker images for pipeline steps
# -------------------------------------------------------
resource "google_artifact_registry_repository" "containers" {
  provider = google-beta

  project       = var.project_id
  location      = var.region
  repository_id = "${var.prefix}-containers"
  format        = "DOCKER"
  description   = "Container images for expiper pipeline components"

  cleanup_policies {
    id     = "keep-recent"
    action = "KEEP"

    most_recent_versions {
      keep_count = 10
    }
  }
}

# -------------------------------------------------------
# Cloud Build trigger — compile & run pipeline on push
#   Only created when github_repo is configured.
# -------------------------------------------------------
resource "google_cloudbuild_trigger" "pipeline" {
  count = var.github_repo != "" ? 1 : 0

  project  = var.project_id
  name     = "${var.prefix}-pipeline-trigger"
  location = var.region

  github {
    owner = split("/", var.github_repo)[0]
    name  = split("/", var.github_repo)[1]

    push {
      branch = "^main$"
    }
  }

  filename        = "cloudbuild.yaml"
  service_account = "projects/${var.project_id}/serviceAccounts/${var.pipeline_sa_email}"

  substitutions = {
    _REGION       = var.region
    _PIPELINE_SA  = var.pipeline_sa_email
    _ARTIFACT_REG = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.containers.repository_id}"
  }
}

# -------------------------------------------------------
# Cloud Build trigger — build training container on
#   changes to training/ directory
# -------------------------------------------------------
resource "google_cloudbuild_trigger" "training_image" {
  count = var.github_repo != "" ? 1 : 0

  project  = var.project_id
  name     = "${var.prefix}-training-image-trigger"
  location = var.region

  github {
    owner = split("/", var.github_repo)[0]
    name  = split("/", var.github_repo)[1]

    push {
      branch = "^main$"
    }
  }

  included_files = ["training/**"]
  filename       = "training/cloudbuild.yaml"

  substitutions = {
    _REGION       = var.region
    _ARTIFACT_REG = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.containers.repository_id}"
  }
}
