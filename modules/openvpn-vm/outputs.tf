output "instance_id" {
  description = "ID of the OpenVPN VM instance"
  value       = civo_instance.openvpn.id
}

output "public_ip" {
  description = "Public IP address of the OpenVPN VM"
  value       = civo_instance.openvpn.public_ip
}

output "private_ip" {
  description = "Private IP address of the OpenVPN VM"
  value       = civo_instance.openvpn.private_ip
}

output "hostname" {
  description = "Hostname of the OpenVPN VM"
  value       = civo_instance.openvpn.hostname
}

output "ssh_key_id" {
  description = "ID of the SSH key used for the VM"
  value       = civo_ssh_key.openvpn_key.id
}
