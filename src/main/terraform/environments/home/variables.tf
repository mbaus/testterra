variable "proxmox_node" {
  type = string
}

variable "template_vm_id" {
  type = number
}

variable "datastore_id" {
  type = string
}

variable "services" {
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
}


variable "proxmox_template_id" {
  description = "Proxmox VM template ID"
  type        = number
}

variable "proxmox_storage" {
  description = "Proxmox storage name for VM disks"
  type        = string
}

variable "proxmox_endpoint" {
  description = "Proxmox API endpoint, e.g. https://10.20.10.2:8006/"
  type        = string
}