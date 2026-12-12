mock_provider "proxmox" {}

run "cluster_firewall_settings" {
  command = plan

  variables {
    cluster = {
      enabled = true
      policies = {
        input  = "ACCEPT"
        output = "DROP"
      }
      log_ratelimit = {
        enabled = true
        burst   = 12
        rate    = "6/second"
      }
    }
  }

  assert {
    condition = (
      proxmox_virtual_environment_cluster_firewall.cluster.enabled &&
      proxmox_virtual_environment_cluster_firewall.cluster.output_policy == "DROP" &&
      proxmox_virtual_environment_cluster_firewall.cluster.log_ratelimit[0].rate == "6/second"
    )
    error_message = "Cluster firewall settings should be passed to the cluster resource."
  }
}
