# -------------------------------------------------------
# Notification channel — email
# -------------------------------------------------------
resource "google_monitoring_notification_channel" "email" {
  count = var.notification_email != "" ? 1 : 0

  project      = var.project_id
  display_name = "${var.prefix} Alerts"
  type         = "email"

  labels = {
    email_address = var.notification_email
  }
}

locals {
  notification_channels = var.notification_email != "" ? [google_monitoring_notification_channel.email[0].name] : []
}

# -------------------------------------------------------
# Alert — Vertex AI endpoint high latency (p99 > 2s)
# -------------------------------------------------------
resource "google_monitoring_alert_policy" "endpoint_latency" {
  project      = var.project_id
  display_name = "${var.prefix} — Prediction latency high"
  combiner     = "OR"

  conditions {
    display_name = "Prediction p99 latency > 2s"

    condition_threshold {
      filter          = "resource.type = \"aiplatform.googleapis.com/Endpoint\" AND metric.type = \"aiplatform.googleapis.com/prediction/online/response_latencies\""
      comparison      = "COMPARISON_GT"
      threshold_value = 2000
      duration        = "300s"

      aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_PERCENTILE_99"
        cross_series_reducer = "REDUCE_MEAN"
      }
    }
  }

  notification_channels = local.notification_channels
}

# -------------------------------------------------------
# Alert — Vertex AI endpoint error rate > 5%
# -------------------------------------------------------
resource "google_monitoring_alert_policy" "endpoint_errors" {
  project      = var.project_id
  display_name = "${var.prefix} — Prediction error rate high"
  combiner     = "OR"

  conditions {
    display_name = "Error rate > 5%"

    condition_threshold {
      filter          = "resource.type = \"aiplatform.googleapis.com/Endpoint\" AND metric.type = \"aiplatform.googleapis.com/prediction/online/error_count\""
      comparison      = "COMPARISON_GT"
      threshold_value = 5
      duration        = "300s"

      aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_RATE"
        cross_series_reducer = "REDUCE_SUM"
      }
    }
  }

  notification_channels = local.notification_channels
}

# -------------------------------------------------------
# Alert — GKE pod crash looping
# -------------------------------------------------------
resource "google_monitoring_alert_policy" "gke_crashloop" {
  project      = var.project_id
  display_name = "${var.prefix} — Pipeline pod CrashLoopBackOff"
  combiner     = "OR"

  conditions {
    display_name = "Container restarts > 5 in 10 min"

    condition_threshold {
      filter          = "resource.type = \"k8s_container\" AND resource.labels.cluster_name = \"${var.gke_cluster_name}\" AND metric.type = \"kubernetes.io/container/restart_count\""
      comparison      = "COMPARISON_GT"
      threshold_value = 5
      duration        = "600s"

      aggregations {
        alignment_period     = "300s"
        per_series_aligner   = "ALIGN_DELTA"
        cross_series_reducer = "REDUCE_SUM"
        group_by_fields      = ["resource.label.pod_name"]
      }
    }
  }

  notification_channels = local.notification_channels
}

# -------------------------------------------------------
# Alert — Pipeline failure (Cloud Logging)
# -------------------------------------------------------
resource "google_monitoring_alert_policy" "pipeline_failure" {
  project      = var.project_id
  display_name = "${var.prefix} — Kubeflow pipeline run failed"
  combiner     = "OR"

  conditions {
    display_name = "Pipeline failure log entries"

    condition_matched_log {
      filter = "resource.type=\"k8s_container\" AND resource.labels.cluster_name=\"${var.gke_cluster_name}\" AND textPayload=~\"Pipeline .* failed\""
    }
  }

  alert_strategy {
    notification_rate_limit {
      period = "300s"
    }
  }

  notification_channels = local.notification_channels
}
