terraform {
  required_version = ">= 1.6.0"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.101.0"
    }
  }
}

provider "proxmox" {
  endpoint = var.proxmox_endpoint

  # Nur für den ersten Test mit dem selbstsignierten
  # Proxmox-Zertifikat. Später durch CA-Vertrauen ersetzen.
  insecure = true
  
  ssh {
    username = "root"
    agent    = true
  }
}
