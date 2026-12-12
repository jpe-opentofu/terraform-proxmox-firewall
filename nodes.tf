resource "proxmox_node_firewall" "nodes" {
  for_each = var.nodes

  node_name                            = each.key
  enabled                              = each.value.enabled
  log_level_forward                    = each.value.log_level_forward
  log_level_in                         = each.value.log_level_in
  log_level_out                        = each.value.log_level_out
  ndp                                  = each.value.ndp
  nf_conntrack_allow_invalid           = each.value.nf_conntrack_allow_invalid
  nf_conntrack_max                     = each.value.nf_conntrack_max
  nf_conntrack_tcp_timeout_established = each.value.nf_conntrack_tcp_timeout_established
  nftables                             = each.value.nftables
  nosmurfs                             = each.value.nosmurfs
  smurf_log_level                      = each.value.smurf_log_level
  tcp_flags_log_level                  = each.value.tcp_flags_log_level

  depends_on = [proxmox_virtual_environment_cluster_firewall.cluster]
}

resource "proxmox_virtual_environment_firewall_rules" "nodes" {
  for_each = {
    for node_name, node in var.nodes : node_name => node
    if length(node.rules) > 0
  }

  node_name = each.key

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
      error_message = "Node firewall rules may reference only keys declared in security_groups."
    }
  }

  depends_on = [
    proxmox_node_firewall.nodes,
    proxmox_virtual_environment_cluster_firewall_security_group.security_groups,
  ]
}
