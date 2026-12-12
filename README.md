# Proxmox Firewall Module

This module manages cluster firewall policies, reusable security groups, node
firewall settings, and firewall options and rules for virtual machines and
containers with the `bpg/proxmox` provider.

## Usage

```hcl
module "firewall" {
  source = "git::https://github.com/jpe-opentofu/terraform-proxmox-firewall.git?ref=v0"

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
        comment = "HTTPS from the documentation network"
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
      rules = [{ security_group = "web" }]
    }
  }
}
```

Configure the `bpg/proxmox` provider in the calling root module. This module
declares the provider source and minimum version but does not configure provider
credentials or endpoints.

See [examples/basic](examples/basic) for a minimal configuration and
[examples/complete](examples/complete) for node, VM, container, security group,
and inline rule examples.

<!-- BEGIN_TF_DOCS -->
## Requirements

The following requirements are needed by this module:

- terraform (>= 1.6)

- proxmox (>= 0.125.0)

## Providers

The following providers are used by this module:

- proxmox (>= 0.125.0)

## Modules

No modules.

## Resources

The following resources are used by this module:

## Required Inputs

The following input variables are required:

### cluster

Description: Cluster firewall state, policies, and log rate limit.

Type:

```hcl
object({
    enabled  = bool
    ebtables = optional(bool)
    policies = object({
      input   = string
      output  = string
      forward = optional(string)
    })
    log_ratelimit = object({
      enabled = bool
      burst   = number
      rate    = string
    })
  })
```

## Optional Inputs

The following input variables are optional (have default values):

### guests

Description: VM and container firewall settings keyed by a stable caller-defined key. Exactly one of vm\_id and container\_id is required.

Type:

```hcl
map(object({
    node_name    = string
    vm_id        = optional(number)
    container_id = optional(number)
    options = optional(object({
      enabled       = optional(bool, true)
      input_policy  = optional(string)
      output_policy = optional(string)
      log_level_in  = optional(string)
      log_level_out = optional(string)
      dhcp          = optional(bool)
      ipfilter      = optional(bool)
      macfilter     = optional(bool)
      ndp           = optional(bool)
      radv          = optional(bool)
    }), {})
    rules = optional(list(object({
      security_group = optional(string)
      type           = optional(string)
      action         = optional(string)
      proto          = optional(string)
      dport          = optional(string)
      sport          = optional(string)
      source         = optional(string)
      dest           = optional(string)
      iface          = optional(string)
      macro          = optional(string)
      log            = optional(string)
      enabled        = optional(bool)
      comment        = optional(string)
    })), [])
  }))
```

Default: `{}`

### nodes

Description: Node firewall settings keyed by Proxmox node name, with optional node-level rules.

Type:

```hcl
map(object({
    enabled                              = optional(bool)
    log_level_forward                    = optional(string)
    log_level_in                         = optional(string)
    log_level_out                        = optional(string)
    ndp                                  = optional(bool)
    nf_conntrack_allow_invalid           = optional(bool)
    nf_conntrack_max                     = optional(number)
    nf_conntrack_tcp_timeout_established = optional(number)
    nftables                             = optional(bool)
    nosmurfs                             = optional(bool)
    smurf_log_level                      = optional(string)
    tcp_flags_log_level                  = optional(string)
    rules = optional(list(object({
      security_group = optional(string)
      type           = optional(string)
      action         = optional(string)
      proto          = optional(string)
      dport          = optional(string)
      sport          = optional(string)
      source         = optional(string)
      dest           = optional(string)
      iface          = optional(string)
      macro          = optional(string)
      log            = optional(string)
      enabled        = optional(bool)
      comment        = optional(string)
    })), [])
  }))
```

Default: `{}`

### security\_groups

Description: Cluster firewall security groups keyed by Proxmox group name.

Type:

```hcl
map(object({
    comment = optional(string)
    rules = optional(list(object({
      security_group = optional(string)
      type           = optional(string)
      action         = optional(string)
      proto          = optional(string)
      dport          = optional(string)
      sport          = optional(string)
      source         = optional(string)
      dest           = optional(string)
      iface          = optional(string)
      macro          = optional(string)
      log            = optional(string)
      enabled        = optional(bool)
      comment        = optional(string)
    })), [])
  }))
```

Default: `{}`

## Outputs

The following outputs are exported:

### guest\_firewall\_enabled

Description: Firewall enabled state keyed by stable guest key.

### security\_group\_names

Description: Security group names keyed by the input map key.
<!-- END_TF_DOCS -->
