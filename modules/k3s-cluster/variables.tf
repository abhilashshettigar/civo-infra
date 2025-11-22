variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "cluster_name" {
  description = "Name of the K3s cluster"
  type        = string
  default     = "k3s-cluster"
}

variable "instance_type" {
  description = "Instance type for K3s cluster nodes"
  type        = string
  default     = "g4s.kube.medium"
}

variable "num_target_nodes" {
  description = "Number of worker nodes in the K3s cluster"
  type        = number
  default     = 3
}

variable "cni" {
  description = "CNI plugin for K3s cluster"
  type        = string
  default     = "cilium"
}

variable "cluster_type" {
  description = "Type of K3s cluster (k3s or talos)"
  type        = string
  default     = "k3s"
}

variable "firewall_id" {
  description = "ID of the firewall to attach to the cluster"
  type        = string
}

variable "kubernetes_version" {
  description = "k3s version"
  type = string
}