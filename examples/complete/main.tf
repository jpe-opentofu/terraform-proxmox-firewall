module "firewall" {
  source = "../../"

  cluster = {
    enabled  = true
    ebtables = false
    policies = {
      input   = "ACCEPT"
      output  = "ACCEPT"
      forward = "DROP"
    }
    log_ratelimit = {
      enabled = true
      burst   = 10
      rate    = "5/second"
    }
  }
  security_groups = {
    web = {
      comment = "Inbound HTTPS access"
      rules = [{
        type    = "in"
        action  = "ACCEPT"
        proto   = "tcp"
        dport   = "443"
        source  = "192.0.2.0/24"
        comment = "HTTPS from a documentation network"
      }]
    }
    monitoring = {
      comment = "Node metrics access"
      rules = [{
        type    = "in"
        action  = "ACCEPT"
        proto   = "tcp"
        dport   = "9100"
        source  = "203.0.113.0/24"
        comment = "Metrics from a documentation network"
      }]
    }
  }
  nodes = {
    node1 = {
      enabled       = true
      log_level_in  = "info"
      log_level_out = "info"
      rules = [{
        security_group = "monitoring"
        comment        = "Allow the node metrics group"
      }]
    }
  }
  guests = {
    frontend = {
      node_name = "node1"
      vm_id     = 101
      options = {
        enabled       = true
        input_policy  = "DROP"
        output_policy = "DROP"
        log_level_in  = "info"
      }
      rules = [
        { security_group = "web", comment = "Allow inbound web access" },
        {
          type    = "out"
          action  = "ACCEPT"
          proto   = "tcp"
          dport   = "443"
          dest    = "198.51.100.0/24"
          comment = "HTTPS to a documentation network"
        },
      ]
    }
    backend = {
      node_name    = "node1"
      container_id = 202
      options = {
        enabled       = true
        input_policy  = "DROP"
        output_policy = "DROP"
        dhcp          = true
      }
      rules = [{
        type    = "in"
        action  = "ACCEPT"
        proto   = "tcp"
        dport   = "8080"
        source  = "192.0.2.0/24"
        comment = "Application access from a documentation network"
      }]
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
}
