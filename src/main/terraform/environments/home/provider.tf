provider "proxmox" {
  endpoint = var.proxmox_endpoint

  # Nur vorübergehend für das selbstsignierte Zertifikat.
  insecure = true

  ssh {
    username = "root"
    agent    = true
  }
}
