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

variable "services" {
  type = map(object({
    vm_id           = number
    name            = string
    role            = string
    cores           = number
    memory_mb       = number
    disk_gb         = number
    bulk_disk_gb    = number
    vlan_id         = optional(number)
    mac_address     = string
    started         = bool
    # Neue Felder (werden vom Modul ignoriert, aber für UniFi & Ansible genutzt):
    ip_address      = string
    subdomain       = optional(string)
    backend_port    = optional(number, 443)
    backend_proto   = optional(string, "https")
    expose_external = optional(bool, false)
    mtls            = optional(bool, false)
    admin_paths = optional(list(string), [])
  }))
}
