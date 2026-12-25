module "service_stack" {
  source = "../../modules/service_stack"

  proxmox_node   = var.proxmox_node
  template_vm_id = var.template_vm_id
  datastore_id   = var.datastore_id

  services = {
    step_ca = {
      vm_id       = 130
      name        = "step-ca"
      role        = "step-ca"
      cores       = 2
      memory_mb   = 2048
      disk_gb     = 16
      mac_address = "02:00:00:00:10:30" # replace if this isn't its actual MAC
      started     = true
      # No vlan_id: untagged
    }

    internal_caddy = {
      vm_id       = 110
      name        = "internal-caddy"
      role        = "caddy"
      cores       = 2
      memory_mb   = 2048
      disk_gb     = 16
      vlan_id     = 80
      mac_address = "02:00:00:00:80:10"
      started     = true
    }

    nextcloud = {
      vm_id       = 120
      name        = "nextcloud"
      role        = "nextcloud"
      cores       = 4
      memory_mb   = 8192
      disk_gb     = 80
      vlan_id     = 80
      mac_address = "02:00:00:00:80:20"
      started     = true
    }
  }
}
