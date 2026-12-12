variable "cluster" {
  description = "Cluster firewall state, policies, and log rate limit."
  type = object({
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
}

variable "security_groups" {
  description = "Cluster firewall security groups keyed by Proxmox group name."
  type = map(object({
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
  default = {}
}

variable "nodes" {
  description = "Node firewall settings keyed by Proxmox node name, with optional node-level rules."
  type = map(object({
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
  default = {}

  validation {
    condition = alltrue(flatten([
      for node in values(var.nodes) : [
        for rule in node.rules :
        (rule.security_group != null) != (
          rule.type != null || rule.action != null || rule.proto != null ||
          rule.dport != null || rule.sport != null || rule.source != null ||
          rule.dest != null || rule.iface != null || rule.macro != null ||
          rule.log != null || rule.enabled != null
        )
      ]
    ]))
    error_message = "Each node rule must be either a security_group reference or a full firewall rule, but not both."
  }
}

variable "guests" {
  description = "VM and container firewall settings keyed by a stable caller-defined key. Exactly one of vm_id and container_id is required."
  type = map(object({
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
  default = {}

  validation {
    condition = alltrue([
      for guest in values(var.guests) :
      (guest.vm_id != null) != (guest.container_id != null)
    ])
    error_message = "Each guest must set exactly one of vm_id or container_id."
  }

  validation {
    condition = alltrue(flatten([
      for guest in values(var.guests) : [
        for rule in guest.rules :
        (rule.security_group != null) != (
          rule.type != null || rule.action != null || rule.proto != null ||
          rule.dport != null || rule.sport != null || rule.source != null ||
          rule.dest != null || rule.iface != null || rule.macro != null ||
          rule.log != null || rule.enabled != null
        )
      ]
    ]))
    error_message = "Each guest rule must be either a security_group reference or a full firewall rule, but not both."
  }
}
