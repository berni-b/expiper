variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "prefix" {
  type = string
}

variable "network" {
  description = "VPC network self-link"
  type        = string
}

variable "subnetwork" {
  description = "Subnetwork self-link"
  type        = string
}

variable "gke_service_account" {
  description = "Service account email for GKE nodes"
  type        = string
}
