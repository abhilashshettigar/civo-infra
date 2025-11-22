# Main Terraform configuration
# This file orchestrates all modules for Civo infrastructure

# Object Store Bucket for Loki Logs
module "loki_storage" {
  source = "./modules/loki-storage"

  bucket_name  = var.loki_bucket_name
  project_name = var.project_name
  environment  = var.environment
  max_size_gb  = var.loki_bucket_size_gb
}

# Firewall for OpenVPN and K3s
module "firewall" {
  source = "./modules/firewall"

  project_name         = var.project_name
  environment          = var.environment
  allowed_ssh_cidr     = var.allowed_ssh_cidr
  allowed_openvpn_cidr = var.allowed_openvpn_cidr
  allowed_k8s_api_cidr = var.allowed_k8s_api_cidr
}

# OpenVPN VM Instance - COMMENTED OUT
# module "openvpn_vm" {
#   source = "./modules/openvpn-vm"
#
#   project_name       = var.project_name
#   environment        = var.environment
#   vm_size            = var.openvpn_vm_size
#   hostname           = var.openvpn_hostname
#   ssh_public_key     = var.ssh_public_key
#   firewall_id        = module.firewall.firewall_id
#   vpn_client_network = var.vpn_client_network
# }

# K3s Cluster
module "k3s_cluster" {
  source = "./modules/k3s-cluster"

  project_name     = var.project_name
  environment      = var.environment
  cluster_name     = var.k3s_cluster_name
  instance_type    = var.k3s_instance_type
  num_target_nodes = var.k3s_num_target_nodes
  cni              = var.k3s_cni
  cluster_type     = var.k3s_cluster_type
  firewall_id      = module.firewall.firewall_id
  kubernetes_version = "1.33.5-k3s1"
}
