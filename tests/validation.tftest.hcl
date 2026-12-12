mock_provider "proxmox" {}

run "reject_mixed_guest_rule" {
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
        rules = [{
          security_group = "web"
          type           = "in"
        }]
      }
    }
  }

  expect_failures = [var.guests]
}
