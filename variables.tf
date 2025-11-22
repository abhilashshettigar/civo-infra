
variable "civo_region" {
  description = "Civo region to deploy resources"
  type        = string
  default     = "LON1"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "civo-infra"
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

# Loki Storage Variables
variable "loki_bucket_name" {
  description = "Name of the object store bucket for Loki logs"
  type        = string
  default     = "loki-logs"
}

variable "loki_bucket_size_gb" {
  description = "Maximum size of the Loki logs bucket in GB"
  type        = number
  default     = 500
}

# OpenVPN VM Variables
variable "openvpn_vm_size" {
  description = "Size of the OpenVPN VM instance"
  type        = string
  default     = "g3.small"
}

variable "openvpn_hostname" {
  description = "Hostname for the OpenVPN VM"
  type        = string
  default     = "openvpn-server"
}

variable "ssh_public_key" {
  description = "SSH public key for VM access"
  type        = string
}

# K3s Cluster Variables
variable "k3s_cluster_name" {
  description = "Name of the K3s cluster"
  type        = string
  default     = "k3s-cluster"
}

variable "k3s_instance_type" {
  description = "Instance type for K3s cluster nodes"
  type        = string
  default     = "g4s.kube.medium"
}

variable "k3s_num_target_nodes" {
  description = "Number of worker nodes in the K3s cluster"
  type        = number
  default     = 3
}

variable "k3s_cni" {
  description = "CNI plugin for K3s cluster"
  type        = string
  default     = "cilium"
  validation {
    condition     = contains(["flannel", "cilium"], var.k3s_cni)
    error_message = "CNI must be either 'flannel' or 'cilium'."
  }
}

variable "k3s_cluster_type" {
  description = "Type of K3s cluster (talos or k3s)"
  type        = string
  default     = "k3s"
  validation {
    condition     = contains(["k3s", "talos"], var.k3s_cluster_type)
    error_message = "Cluster type must be either 'k3s' or 'talos'."
  }
}

# Firewall Variables
variable "allowed_ssh_cidr" {
  description = "CIDR blocks allowed to SSH into OpenVPN VM"
  type        = list(string)
  default     = ["106.222.203.217/32"]
}

variable "allowed_openvpn_cidr" {
  description = "CIDR blocks allowed to connect to OpenVPN"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "allowed_k8s_api_cidr" {
  description = "CIDR blocks allowed to access Kubernetes API"
  type        = list(string)
  default     = ["10.8.0.0/24"]
}

variable "vpn_client_network" {
  description = "VPN client network CIDR"
  type        = string
  default     = "10.8.0.0/24"
}
