resource "proxmox_virtual_environment_cluster_firewall" "cluster" {
  enabled        = var.cluster.enabled
  ebtables       = var.cluster.ebtables
  input_policy   = var.cluster.policies.input
  output_policy  = var.cluster.policies.output
  forward_policy = var.cluster.policies.forward

  log_ratelimit {
    enabled = var.cluster.log_ratelimit.enabled
    burst   = var.cluster.log_ratelimit.burst
    rate    = var.cluster.log_ratelimit.rate
  }
}

resource "proxmox_virtual_environment_cluster_firewall_security_group" "security_groups" {
  for_each = var.security_groups

  name    = each.key
  comment = each.value.comment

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
      error_message = "Security group rules may reference only keys declared in security_groups."
    }
  }

  depends_on = [proxmox_virtual_environment_cluster_firewall.cluster]
}
