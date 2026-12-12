mock_provider "proxmox" {}

run "node_firewall_and_rules" {
  command = plan

  variables {
    cluster = {
      enabled = true
      policies = {
        input  = "ACCEPT"
        output = "ACCEPT"
      }
      log_ratelimit = {
        enabled = true
        burst   = 10
        rate    = "5/second"
      }
    }
    security_groups = {
      monitoring = { rules = [] }
    }
    nodes = {
      node1 = {
        enabled = true
        rules = [{
          security_group = "monitoring"
          comment        = "Attach the monitoring group"
        }]
      }
    }
  }

  assert {
    condition = (
      proxmox_node_firewall.nodes["node1"].enabled &&
      proxmox_virtual_environment_firewall_rules.nodes["node1"].rule[0].security_group == "monitoring"
    )
    error_message = "Node firewall settings and rules should be managed for each node key."
  }
}
