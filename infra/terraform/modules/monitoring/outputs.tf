output "notification_channel_ids" {
  value = local.notification_channels
}

output "endpoint_latency_alert_id" {
  value = google_monitoring_alert_policy.endpoint_latency.name
}
