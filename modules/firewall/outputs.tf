output "firewall_id" {
  description = "ID of the firewall"
  value       = civo_firewall.main.id
}

output "firewall_name" {
  description = "Name of the firewall"
  value       = civo_firewall.main.name
}
