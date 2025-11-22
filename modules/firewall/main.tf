resource "civo_firewall" "main" {
  name                 = "${var.project_name}-${var.environment}-firewall"
  create_default_rules = false

  # SSH access rule
  ingress_rule {
    protocol   = "tcp"
    port_range = "22"
    cidr       = var.allowed_ssh_cidr
    label      = "SSH access"
    action     = "allow"
  }

  # OpenVPN UDP rule - COMMENTED OUT
  # ingress_rule {
  #   protocol   = "udp"
  #   port_range = "1194"
  #   cidr       = var.allowed_openvpn_cidr
  #   label      = "OpenVPN UDP"
  #   action     = "allow"
  # }

  # HTTP access rule
  ingress_rule {
    protocol   = "tcp"
    port_range = "80"
    cidr       = ["0.0.0.0/0"]
    label      = "HTTP access"
    action     = "allow"
  }

  # HTTPS access rule
  ingress_rule {
    protocol   = "tcp"
    port_range = "443"
    cidr       = ["0.0.0.0/0"]
    label      = "HTTPS access"
    action     = "allow"
  }

  # Kubernetes API Server access (for K3s) - publicly accessible
  ingress_rule {
    protocol   = "tcp"
    port_range = "6443"
    cidr       = ["0.0.0.0/0"]
    label      = "Kubernetes API (Public)"
    action     = "allow"
  }

  # Allow all outbound traffic
  egress_rule {
    protocol   = "tcp"
    port_range = "1-65535"
    cidr       = ["0.0.0.0/0"]
    label      = "All outbound"
    action     = "allow"
  }
}
