output "security_group_names" {
  description = "Security group names keyed by the input map key."
  value       = { for key, group in proxmox_virtual_environment_cluster_firewall_security_group.security_groups : key => group.name }
}

output "guest_firewall_enabled" {
  description = "Firewall enabled state keyed by stable guest key."
  value       = { for key, options in proxmox_virtual_environment_firewall_options.guests : key => options.enabled }
}
