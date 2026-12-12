resource "proxmox_virtual_environment_firewall_options" "guests" {
  for_each = var.guests

  node_name     = each.value.node_name
  vm_id         = each.value.vm_id
  container_id  = each.value.container_id
  enabled       = each.value.options.enabled
  input_policy  = each.value.options.input_policy
  output_policy = each.value.options.output_policy
  log_level_in  = each.value.options.log_level_in
  log_level_out = each.value.options.log_level_out
  dhcp          = each.value.options.dhcp
  ipfilter      = each.value.options.ipfilter
  macfilter     = each.value.options.macfilter
  ndp           = each.value.options.ndp
  radv          = each.value.options.radv

  depends_on = [proxmox_virtual_environment_cluster_firewall.cluster]
}

resource "proxmox_virtual_environment_firewall_rules" "guests" {
  for_each = var.guests

  node_name    = each.value.node_name
  vm_id        = each.value.vm_id
  container_id = each.value.container_id

  dynamic "rule" {
    for_each = each.value.rules

    content {
      action         = rule.value.action
      comment        = rule.value.comment
      dest           = rule.value.dest
      dport          = rule.value.dport
      enabled        = rule.value.enabled
      iface          = rule.value.iface
      log            = rule.value.log
      macro          = rule.value.macro
      proto          = rule.value.proto
      security_group = rule.value.security_group
      source         = rule.value.source
      sport          = rule.value.sport
      type           = rule.value.type
    }
  }

  lifecycle {
    precondition {
      condition = alltrue([
        for rule in each.value.rules :
        rule.security_group == null || contains(keys(var.security_groups), rule.security_group)
      ])
      error_message = "Guest firewall rules may reference only keys declared in security_groups."
    }
  }

  depends_on = [
    proxmox_virtual_environment_firewall_options.guests,
    proxmox_virtual_environment_cluster_firewall_security_group.security_groups,
  ]
}
