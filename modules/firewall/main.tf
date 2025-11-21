resource "civo_firewall" "main" {
  name                 = "${var.project_name}-${var.environment}-firewall"
  create_default_rules = false
}

# SSH access rule
resource "civo_firewall_rule" "ssh" {
  firewall_id = civo_firewall.main.id
  protocol    = "tcp"
  start_port  = "22"
  end_port    = "22"
  cidr        = var.allowed_ssh_cidr
  direction   = "ingress"
  label       = "SSH access"
}

# OpenVPN UDP rule
resource "civo_firewall_rule" "openvpn_udp" {
  firewall_id = civo_firewall.main.id
  protocol    = "udp"
  start_port  = "1194"
  end_port    = "1194"
  cidr        = var.allowed_openvpn_cidr
  direction   = "ingress"
  label       = "OpenVPN UDP"
}

# HTTP access rule
resource "civo_firewall_rule" "http" {
  firewall_id = civo_firewall.main.id
  protocol    = "tcp"
  start_port  = "80"
  end_port    = "80"
  cidr        = ["0.0.0.0/0"]
  direction   = "ingress"
  label       = "HTTP access"
}

# HTTPS access rule
resource "civo_firewall_rule" "https" {
  firewall_id = civo_firewall.main.id
  protocol    = "tcp"
  start_port  = "443"
  end_port    = "443"
  cidr        = ["0.0.0.0/0"]
  direction   = "ingress"
  label       = "HTTPS access"
}

# Kubernetes API Server access (for K3s)
resource "civo_firewall_rule" "k8s_api" {
  firewall_id = civo_firewall.main.id
  protocol    = "tcp"
  start_port  = "6443"
  end_port    = "6443"
  cidr        = ["0.0.0.0/0"]
  direction   = "ingress"
  label       = "Kubernetes API"
}

# Allow all outbound traffic
resource "civo_firewall_rule" "outbound" {
  firewall_id = civo_firewall.main.id
  protocol    = "tcp"
  start_port  = "1"
  end_port    = "65535"
  cidr        = ["0.0.0.0/0"]
  direction   = "egress"
  label       = "All outbound"
}
