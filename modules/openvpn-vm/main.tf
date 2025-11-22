data "civo_size" "vm_size" {
  filter {
    key    = "name"
    values = [var.vm_size]
  }
}

data "civo_disk_image" "ubuntu" {
  filter {
    key    = "name"
    values = ["ubuntu-jammy"]
  }
}

# Create SSH key
resource "civo_ssh_key" "openvpn_key" {
  name       = "${var.project_name}-${var.environment}-openvpn-key"
  public_key = var.ssh_public_key
}

# Prepare user-data script with variable substitution
locals {
  vpn_network_parts  = split("/", var.vpn_client_network)
  vpn_network_base   = local.vpn_network_parts[0]
  vpn_network_prefix = local.vpn_network_parts[1]
  vpn_network_mask   = cidrnetmask(var.vpn_client_network)

  user_data = templatefile("${path.module}/user-data.sh", {
    VPN_CLIENT_NETWORK_BASE = local.vpn_network_base
    VPN_CLIENT_NETWORK_MASK = local.vpn_network_mask
    VPN_CLIENT_NETWORK_CIDR = var.vpn_client_network
  })
}

# Create OpenVPN VM instance
resource "civo_instance" "openvpn" {
  hostname   = "${var.project_name}-${var.environment}-${var.hostname}"
  size       = element(data.civo_size.vm_size.sizes, 0).name
  disk_image = element(data.civo_disk_image.ubuntu.diskimages, 0).id

  firewall_id = var.firewall_id
  sshkey_id   = civo_ssh_key.openvpn_key.id

  script = local.user_data

  tags = ["openvpn", "vpn-server", var.environment, var.project_name]
}
