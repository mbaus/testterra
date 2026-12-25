module "service_stack" {
  source = "../../modules/service_stack"

  proxmox_node   = var.proxmox_node
  template_vm_id = var.template_vm_id
  datastore_id   = var.datastore_id
  services       = var.services
  
}

module "step_ca" {
  source = "../../modules/service_stack"

  name        = "step-ca"
  vmid        = 130
  description = "Internal Smallstep CA"

  # An das Interface deines Moduls anpassen:
  template_id = var.proxmox_template_id
  storage     = var.proxmox_storage
  bridge      = "vmbr0"
  model       = "virtio"

  # Management-Netz: untagged, kein VLAN-Tag
  vlan_tag = null
  cores    = 2
  memory   = 2048
  disk_gb  = 16

  # MAC für die DHCP-Reservierung im UDM-SE.
  # Die VM erhält ihre IP per DHCP; die Reservierung erfolgt außerhalb Terraform.
  network = {
    mac_address = "02:00:00:00:10:30"
  }

  # Die VM soll zunächst laufen, damit Ansible sie konfigurieren kann.
  started = true
}

output "step_ca_mac" {
  value = "02:00:00:00:10:30"
}
