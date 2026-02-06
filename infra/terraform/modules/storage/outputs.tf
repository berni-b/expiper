output "raw_bucket_name" {
  value = google_storage_bucket.raw.name
}

output "artifacts_bucket_name" {
  value = google_storage_bucket.artifacts.name
}

output "pipeline_bucket_name" {
  value = google_storage_bucket.pipeline_root.name
}

output "bigquery_dataset_id" {
  value = google_bigquery_dataset.features.dataset_id
}
