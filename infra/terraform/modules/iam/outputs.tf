output "pipeline_sa_email" {
  value = google_service_account.pipeline.email
}

output "training_sa_email" {
  value = google_service_account.training.email
}

output "gke_service_account_email" {
  value = google_service_account.gke.email
}
