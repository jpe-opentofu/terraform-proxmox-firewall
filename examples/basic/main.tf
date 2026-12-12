module "firewall" {
  source = "../../"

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
      comment = "Example HTTPS access"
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
  nodes = {}
  guests = {
    frontend = {
      node_name = "node1"
      vm_id     = 101
      options = {
        enabled       = true
        input_policy  = "DROP"
        output_policy = "DROP"
      }
      rules = [{ security_group = "web", comment = "Allow web group" }]
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
}
