mock_provider "proxmox" {}

run "vm_and_container_firewalls" {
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
      web = { rules = [] }
    }
    guests = {
      frontend = {
        node_name = "node1"
        vm_id     = 101
        options   = { enabled = true }
        rules = [
          { security_group = "web", comment = "Attach web group" },
          { type = "out", action = "ACCEPT", proto = "tcp", dport = "443", dest = "198.51.100.0/24" },
        ]
      }
      backend = {
        node_name    = "node1"
        container_id = 202
        options      = { enabled = false, dhcp = true }
        rules        = []
      }
    }
  }

  assert {
    condition = (
      output.guest_firewall_enabled == { frontend = true, backend = false } &&
      proxmox_virtual_environment_firewall_rules.guests["frontend"].rule[0].security_group == "web" &&
      proxmox_virtual_environment_firewall_rules.guests["frontend"].rule[1].dest == "198.51.100.0/24" &&
      proxmox_virtual_environment_firewall_options.guests["backend"].container_id == 202
    )
    error_message = "VM and container maps should create their options and mixed rule forms."
  }
}
