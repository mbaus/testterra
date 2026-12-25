variable "proxmox_node" {
  description = "Name des Proxmox-Nodes"
  type        = string
}

variable "template_vm_id" {
  description = "VM-ID der Cloud-Init-Vorlage"
  type        = number
}

variable "datastore_id" {
  description = "Datastore für VM-Systemdisks"
  type        = string
}

variable "services" {
  description = "VMs und deren Netzwerkzuordnung, die dieser Stack bereitstellt"
  type = map(object({
    vm_id       = number
    name        = string
    role        = string
    cores       = number
    memory_mb   = number
    disk_gb     = number
    vlan_id     = optional(number)
    mac_address = string
    started     = bool
  }))

  validation {
    condition = (
      length(distinct([
        for service in values(var.services) :
        lower(service.mac_address)
      ])) == length(var.services)
    )
    error_message = "Jede VM muss eine eindeutige MAC-Adresse haben."
  }
}
