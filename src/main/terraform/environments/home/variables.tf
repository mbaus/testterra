variable "proxmox_node" {
  type = string
}

variable "proxmox_api_token" {
  type      = string
  sensitive = true
}

variable "template_vm_id" {
  description = "ID der vorbereiteten Ubuntu-Cloud-Init-Vorlage"
  type        = number
}

variable "fast_datastore_id" {
  description = "Datastore auf dem M.2-ZFS"
  type        = string
  default     = "local-zfs"
}

variable "bulk_datastore_id" {
  description = "Datastore auf dem HDD-ZFS"
  type        = string
  default     = "Tank"
}

variable "proxmox_endpoint" {
  description = "Proxmox API endpoint"
  type        = string
}

# --- NEU: UniFi UDM-SE Variablen ---
variable "unifi_api_url" {
  description = "URL deiner UDM-SE (z. B. https://10.20.10.1)"
  type        = string
}

variable "unifi_api_key" {
  description = "Lokaler API-Key aus der UDM-SE (Settings -> Control Plane -> Integrations)"
  type        = string
  sensitive   = true
}

variable "domain_name" {
  description = "Deine Hauptdomain (z. B. dacomb.org)"
  type        = string
}

# --- ERWEITERT: Services Map ---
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
    # Neue Felder für UniFi DHCP/DNS & Caddy:
    ip_address      = string                # Feste IP für DHCP-Reservierung
    subdomain       = optional(string)      # z. B. "nextcloud" -> ergibt nextcloud.<domain_name>
    backend_port    = optional(number, 443) # Port auf dem Zielserver
    backend_proto   = optional(string, "https")
    expose_external = optional(bool, false) # Soll über DMZ-Caddy ins Internet?
    mtls            = optional(bool, false) # Client-Zertifikat erforderlich?
    admin_paths = optional(list(string), []) # Auschluss von Admin oberflächen für extern und nicht admins
  }))
}
