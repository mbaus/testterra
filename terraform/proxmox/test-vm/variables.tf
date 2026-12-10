variable "proxmox_endpoint" {
  description = "Proxmox-API-Endpunkt, z. B. https://192.168.30.2:8006/"
  type        = string
}

variable "proxmox_node_name" {
  description = "Exakter Node-Name in Proxmox"
  type        = string
  default     = "proxmox"
}

variable "vm_id" {
  description = "Freie VM-ID für die Test-VM"
  type        = number
  default     = 110
}

variable "ssh_public_key_path" {
  description = "Pfad zum öffentlichen SSH-Schlüssel auf dem Mac"
  type        = string
  default     = "~/.ssh/proxmox_r_ed25519.pub"
}
