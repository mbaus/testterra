variable "proxmox_node" {
  type = string
}

variable "template_vm_id" {
  description = "ID der vorbereiteten Ubuntu-Cloud-Init-Vorlage"
  type        = number
}

variable "fast_datastore_id" {
  description = "ZFS-Datastore auf dem M.2-Speicher"
  type        = string
  default     = "local-zfs"
}

variable "bulk_datastore_id" {
  description = "ZFS-Datastore auf den HDDs"
  type        = string
  default     = "Tank"
}

variable "proxmox_endpoint" {
  description = "Proxmox API endpoint"
  type        = string
}

variable "services" {
  type = map(object({
    vm_id        = number
    name         = string
    role         = string
    cores        = number
    memory_mb    = number
    disk_gb      = number
    bulk_disk_gb = number
    vlan_id      = optional(number)
    mac_address  = string
    started      = bool
  }))
}
