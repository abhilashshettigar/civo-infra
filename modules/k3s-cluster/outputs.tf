output "cluster_id" {
  description = "ID of the K3s cluster"
  value       = civo_kubernetes_cluster.k3s.id
}

output "cluster_name" {
  description = "Name of the K3s cluster"
  value       = civo_kubernetes_cluster.k3s.name
}

output "api_endpoint" {
  description = "API endpoint of the K3s cluster"
  value       = civo_kubernetes_cluster.k3s.api_endpoint
}

output "kubeconfig" {
  description = "Kubeconfig for the K3s cluster"
  value       = civo_kubernetes_cluster.k3s.kubeconfig
  sensitive   = true
}

output "dns_entry" {
  description = "DNS entry for the K3s cluster"
  value       = civo_kubernetes_cluster.k3s.dns_entry
}

output "master_ip" {
  description = "Master IP of the K3s cluster"
  value       = civo_kubernetes_cluster.k3s.master_ip
}

output "status" {
  description = "Status of the K3s cluster"
  value       = civo_kubernetes_cluster.k3s.status
}

output "kubeconfig_file_path" {
  description = "Path to the saved kubeconfig file"
  value       = local_file.kubeconfig.filename
}
