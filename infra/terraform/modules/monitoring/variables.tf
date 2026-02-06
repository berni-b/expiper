variable "project_id" {
  type = string
}

variable "prefix" {
  type = string
}

variable "notification_email" {
  description = "Email address for alert notifications"
  type        = string
  default     = ""
}

variable "gke_cluster_name" {
  description = "Name of the GKE cluster to monitor"
  type        = string
}

variable "vertex_endpoint_id" {
  description = "Vertex AI endpoint resource ID"
  type        = string
}
