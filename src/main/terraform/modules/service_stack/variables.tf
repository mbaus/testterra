variable "proxmox_node" {
  type = string
}

variable "template_vm_id" {
  type = number
}

variable "fast_datastore_id" {
  type = string
}

variable "bulk_datastore_id" {
  type = string
}

variable "user_data_file_id" {
  type = string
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
