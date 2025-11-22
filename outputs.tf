# output "openvpn_public_ip" {
#   description = "Public IP address of the OpenVPN server"
#   value       = module.openvpn_vm.public_ip
# }

# output "openvpn_vm_id" {
#   description = "ID of the OpenVPN VM instance"
#   value       = module.openvpn_vm.instance_id
# }

output "k3s_cluster_id" {
  description = "ID of the K3s cluster"
  value       = module.k3s_cluster.cluster_id
}

output "k3s_cluster_name" {
  description = "Name of the K3s cluster"
  value       = module.k3s_cluster.cluster_name
}

output "k3s_api_endpoint" {
  description = "API endpoint of the K3s cluster"
  value       = module.k3s_cluster.api_endpoint
}

output "k3s_kubeconfig" {
  description = "Kubeconfig for the K3s cluster"
  value       = module.k3s_cluster.kubeconfig
  sensitive   = true
}

output "loki_bucket_name" {
  description = "Name of the Loki logs bucket"
  value       = module.loki_storage.bucket_name
}

output "loki_bucket_url" {
  description = "URL of the Loki logs bucket"
  value       = module.loki_storage.bucket_url
}

output "loki_access_key_id" {
  description = "Access key ID for the Loki bucket"
  value       = module.loki_storage.access_key_id
  sensitive   = true
}

# Note: Secret access key is not exposed by the Terraform provider
# Retrieve it using: civo objectstore credential secret --access-key=$(terraform output -raw loki_access_key_id)

output "loki_endpoint" {
  description = "Endpoint URL for the Loki bucket"
  value       = module.loki_storage.endpoint
}

output "firewall_id" {
  description = "ID of the firewall"
  value       = module.firewall.firewall_id
}

# output "openvpn_connection_info" {
#   description = "Information for connecting to OpenVPN"
#   value = {
#     server_ip = module.openvpn_vm.public_ip
#     port      = 1194
#     protocol  = "udp"
#   }
# }
