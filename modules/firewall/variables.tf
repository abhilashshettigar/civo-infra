variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "CIDR blocks allowed to SSH"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "allowed_openvpn_cidr" {
  description = "CIDR blocks allowed to connect to OpenVPN"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
