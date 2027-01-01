provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
  # Nur vorübergehend für das selbstsignierte Zertifikat.
  insecure  = true

  ssh {
    username = "root"
    agent    = true
  }
}

provider "unifi" {
  api_key        = var.unifi_api_key
  api_url        = var.unifi_api_url # z. B. "https://10.20.10.1"
  site           = "default"
  allow_insecure = true              # Wegen selbstsigniertem Zertifikat der UDM-SE
}