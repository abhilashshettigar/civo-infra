variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vm_size" {
  description = "Size of the VM instance"
  type        = string
  default     = "g3.small"
}

variable "hostname" {
  description = "Hostname for the VM"
  type        = string
  default     = "openvpn-server"
}

variable "ssh_public_key" {
  description = "SSH public key for VM access"
  type        = string
}

variable "firewall_id" {
  description = "ID of the firewall to attach to the VM"
  type        = string
}

variable "vpn_client_network" {
  description = "VPN client network CIDR"
  type        = string
  default     = "10.8.0.0/24"
}
