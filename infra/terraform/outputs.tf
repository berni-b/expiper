output "gke_cluster_endpoint" {
  description = "GKE cluster endpoint for Kubeflow Pipelines"
  value       = module.gke.cluster_endpoint
  sensitive   = true
}

output "gke_cluster_name" {
  description = "GKE cluster name"
  value       = module.gke.cluster_name
}

output "raw_data_bucket" {
  description = "GCS bucket for raw data ingestion"
  value       = module.storage.raw_bucket_name
}

output "artifacts_bucket" {
  description = "GCS bucket for model artifacts"
  value       = module.storage.artifacts_bucket_name
}

output "pipeline_root_bucket" {
  description = "GCS bucket used as Kubeflow pipeline root"
  value       = module.storage.pipeline_bucket_name
}

output "bigquery_dataset" {
  description = "BigQuery dataset for feature store"
  value       = module.storage.bigquery_dataset_id
}

output "vertex_metadata_store" {
  description = "Vertex AI Metadata Store ID"
  value       = module.vertex_ai.metadata_store_id
}

output "vertex_tensorboard" {
  description = "Vertex AI Tensorboard instance name"
  value       = module.vertex_ai.tensorboard_name
}

output "vertex_endpoint_id" {
  description = "Vertex AI prediction endpoint ID"
  value       = module.vertex_ai.endpoint_id
}

output "artifact_registry_repo" {
  description = "Artifact Registry repository for pipeline containers"
  value       = module.cicd.artifact_registry_repo
}

output "pipeline_service_account" {
  description = "Service account email for pipeline execution"
  value       = module.iam.pipeline_sa_email
}
