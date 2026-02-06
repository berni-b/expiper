variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "Default GCP region"
  type        = string
  default     = "us-central1"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "github_repo" {
  description = "GitHub repository in owner/repo format for Cloud Build triggers"
  type        = string
  default     = ""
}

variable "notification_email" {
  description = "Email address for monitoring alert notifications"
  type        = string
  default     = ""
}
