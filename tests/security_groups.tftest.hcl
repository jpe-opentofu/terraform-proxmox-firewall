mock_provider "proxmox" {}

run "security_group_rules" {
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
      web = {
        rules = [{
          type    = "in"
          action  = "ACCEPT"
          proto   = "tcp"
          dport   = "443"
          source  = "192.0.2.0/24"
          comment = "HTTPS from a documentation network"
        }]
      }
    }
  }

  assert {
    condition = (
      output.security_group_names == { web = "web" } &&
      proxmox_virtual_environment_cluster_firewall_security_group.security_groups["web"].rule[0].dport == "443"
    )
    error_message = "Security group keys and rules should map to the provider resource."
  }
}
