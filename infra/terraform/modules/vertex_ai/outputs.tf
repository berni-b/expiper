output "metadata_store_id" {
  value = google_vertex_ai_metadata_store.default.id
}

output "tensorboard_name" {
  value = google_vertex_ai_tensorboard.default.name
}

output "endpoint_id" {
  value = google_vertex_ai_endpoint.serving.id
}

output "endpoint_name" {
  value = google_vertex_ai_endpoint.serving.name
}
