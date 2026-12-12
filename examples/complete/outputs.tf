output "security_group_names" {
  description = "Security group names keyed by the input map key."
  value       = module.firewall.security_group_names
}

output "guest_firewall_enabled" {
  description = "Firewall enabled state keyed by guest key."
  value       = module.firewall.guest_firewall_enabled
}
