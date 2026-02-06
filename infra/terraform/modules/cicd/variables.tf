variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "prefix" {
  type = string
}

variable "github_repo" {
  description = "GitHub repository in owner/repo format"
  type        = string
  default     = ""
}

variable "pipeline_sa_email" {
  description = "Pipeline service account email for Cloud Build to impersonate"
  type        = string
}
