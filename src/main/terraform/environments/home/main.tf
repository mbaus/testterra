module "service_stack" {
  source = "../../modules/service_stack"

  proxmox_node      = var.proxmox_node
  template_vm_id    = var.template_vm_id
  fast_datastore_id = var.fast_datastore_id
  bulk_datastore_id = var.bulk_datastore_id

  services = {
    step_ca = {
      vm_id        = 130
      name         = "step-ca"
      role         = "step-ca"
      cores        = 2
      memory_mb    = 2048
      disk_gb      = 16
      bulk_disk_gb = 0
      mac_address  = "02:00:00:00:10:30"
      started      = true
      # Kein vlan_id: untagged Management-Netz
    }

    internal_caddy = {
      vm_id        = 110
      name         = "internal-caddy"
      role         = "caddy"
      cores        = 2
      memory_mb    = 2048
      disk_gb      = 16
      bulk_disk_gb = 0
      vlan_id      = 80
      mac_address  = "02:00:00:00:80:10"
      started      = true
    }

    nextcloud = {
      vm_id        = 120
      name         = "nextcloud"
      role         = "nextcloud"
      cores        = 4
      memory_mb    = 8192
      disk_gb      = 32
      bulk_disk_gb = 500
      vlan_id      = 80
      mac_address  = "02:00:00:00:80:20"
      started      = true
    }

    euro_office = {
      vm_id        = 121
      name         = "euro-office"
      role         = "euro-office"
      cores        = 4
      memory_mb    = 8192
      disk_gb      = 32
      bulk_disk_gb = 0
      vlan_id      = 80
      mac_address  = "02:00:00:00:80:21"
      started      = true
    }

    paperless = {
      vm_id        = 122
      name         = "paperless-ngx"
      role         = "paperless"
      cores        = 4
      memory_mb    = 8192
      disk_gb      = 32
      bulk_disk_gb = 500
      vlan_id      = 80
      mac_address  = "02:00:00:00:80:22"
      started      = true
    }

    immich = {
      vm_id        = 123
      name         = "immich"
      role         = "immich"
      cores        = 4
      memory_mb    = 8192
      disk_gb      = 32
      bulk_disk_gb = 1000
      vlan_id      = 80
      mac_address  = "02:00:00:00:80:23"
      started      = true
    }

    dmz_caddy = {
      vm_id        = 131
      name         = "dmz-caddy"
      role         = "caddy-dmz"
      cores        = 2
      memory_mb    = 2048
      disk_gb      = 16
      bulk_disk_gb = 0
      vlan_id      = 85
      mac_address  = "02:00:00:00:85:10"
      started      = false
    }
  }
}
