output "network_id" {
  value = google_compute_network.vpc.id
}

output "network_name" {
  value = google_compute_network.vpc.name
}

output "subnetwork_id" {
  value = google_compute_subnetwork.primary.id
}

output "subnetwork_name" {
  value = google_compute_subnetwork.primary.name
}

output "pods_range_name" {
  value = google_compute_subnetwork.primary.secondary_ip_range[0].range_name
}

output "services_range_name" {
  value = google_compute_subnetwork.primary.secondary_ip_range[1].range_name
}
