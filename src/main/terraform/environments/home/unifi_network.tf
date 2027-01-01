locals {
  internal_caddy_ip = var.services["internal_caddy"].ip_address
  nextcloud_vm_ip   = var.services["nextcloud"].ip_address
  mini_pc_ip        = "10.20.10.80"  # Ubuntu 26.04 Mini-PC (KI & Monitoring)
  pbs_vm_ip         = "10.20.10.76" # Proxmox Backup Server (VM 100)

  # Alle Dienste aus var.services, die eine Subdomain haben
  proxied_services = {
    for k, v in var.services : k => v
    if v.subdomain != null
  }

  # Zusätzliche Subdomains auf bereits vorhandenen Hosts (Co-Hosted Dienste)
  extra_split_horizon_records = [
    "office",  # Collabora auf Nextcloud-VM (10.20.80.20)
    "secrets", # OpenBao auf Ops-Tools-VM (10.20.80.28)
    "music"    # Navidrome auf Phase3-Media-VM (10.20.80.30)
  ]
}

# 1. Feste DHCP-IP-Reservierungen für ALLE VMs in der UDM-SE
resource "unifi_user" "vm_dhcp" {
  for_each = var.services

  mac      = each.value.mac_address
  name     = each.value.name
  fixed_ip = each.value.ip_address
  note     = "Terraform managed (VM ID: ${each.value.vm_id}, Role: ${each.value.role})"
}

# 2. Split-Horizon DNS A-Records für alle Dienste in var.services -> internal-caddy
resource "unifi_dns_record" "split_horizon_services" {
  for_each = local.proxied_services

  name   = "${each.value.subdomain}.${var.domain_name}"
  type   = "A"
  record = local.internal_caddy_ip
  ttl    = 300
}

# 3. Split-Horizon DNS A-Records für Co-Hosted Dienste -> internal-caddy
resource "unifi_dns_record" "split_horizon_extra" {
  for_each = toset(local.extra_split_horizon_records)

  name   = "${each.value}.${var.domain_name}"
  type   = "A"
  record = local.internal_caddy_ip
  ttl    = 300
}

# 4. Direkte interne DNS-Records für Infrastruktur-Hosts (ohne Reverse Proxy)
resource "unifi_dns_record" "step_ca_dns" {
  name   = "step-ca.${var.domain_name}"
  type   = "A"
  record = var.services["step_ca"].ip_address
  ttl    = 300
}

resource "unifi_dns_record" "pbs_dns" {
  name   = "pbs.${var.domain_name}"
  type   = "A"
  record = local.pbs_vm_ip
  ttl    = 300
}

resource "unifi_dns_record" "ai_dns" {
  name   = "ai.${var.domain_name}"
  type   = "A"
  record = local.internal_caddy_ip
  ttl    = 300
}

resource "unifi_dns_record" "grafana_dns" {
  name   = "grafana.${var.domain_name}"
  type   = "A"
  record = local.internal_caddy_ip
  ttl    = 300
}

# 5. Interner MX-Record für Mailcow (damit interne System-Mails an @dacomb.org zugestellt werden)
resource "unifi_dns_record" "internal_mx" {
  name     = var.domain_name
  type     = "MX"
  record   = "mail.${var.domain_name}"
  priority = 10
}
