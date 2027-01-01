locals {
  # Alle Dienste aus var.services + das Co-Hosted Euro-Office (Collabora auf Nextcloud-VM)
  exported_caddy_services = concat(
    [
      for k, v in local.proxied_services : {
        fqdn            = "${v.subdomain}.${var.domain_name}"
        backend_url     = "${v.backend_proto}://${v.ip_address}:${v.backend_port}"
        expose_external = v.expose_external
        mtls            = v.mtls
      }
    ],
    [
      {
        fqdn            = "office.${var.domain_name}"
        backend_url     = "https://${local.nextcloud_vm_ip}:443"
        expose_external = var.services["nextcloud"].expose_external
        mtls            = var.services["nextcloud"].mtls
      },
      {
        fqdn            = "ai.${var.domain_name}"
        backend_url     = "https://${local.mini_pc_ip}:443"
        expose_external = false
        mtls            = false
      },
      {
        fqdn            = "grafana.${var.domain_name}"
        backend_url     = "https://${local.mini_pc_ip}:443"
        expose_external = false
        mtls            = false
      },
      {
        fqdn            = "secrets.${var.domain_name}"
        backend_url     = "https://${var.services["ops_tools"].ip_address}:443"
        expose_external = false
        mtls            = true
      }
    ]
  )
}

resource "local_file" "ansible_inventory" {
  # Exakter Pfad aus deiner ansible.cfg!
  filename = "${path.module}/../../../ansible/inventory/home/hosts.yml"
  file_permission = "0644"
  content = yamlencode({
    all = {
      vars = {
        ansible_user = "ansible"
      }
      children = {
        ca_servers = {
          hosts = {
            (var.services["step_ca"].name) = {
              ansible_host     = var.services["step_ca"].ip_address
              step_ca_dns_name = "step-ca.${var.domain_name}"
            }
          }
        }
        # Passt direkt zu 'hosts: proxies' in deiner site.yml & 'hosts: caddy_dmz' in shutdown_dmz.yml
        proxies = {
          children = {
            caddy_dmz = {
              hosts = {
                (var.services["dmz_caddy"].name) = {
                  ansible_host = var.services["dmz_caddy"].ip_address
                  caddy_role   = "dmz"
                }
              }
            }
            caddy_internal = {
              hosts = {
                (var.services["internal_caddy"].name) = {
                  ansible_host = var.services["internal_caddy"].ip_address
                  caddy_role   = "internal"
                }
              }
            }
          }
        }
        app_servers = {
          children = merge(
            {
              for k, v in local.proxied_services : (v.role) => {
                hosts = {
                  (v.name) = {
                    ansible_host     = v.ip_address
                    service_fqdn     = "${v.subdomain}.${var.domain_name}"
                    has_bulk_storage = v.bulk_disk_gb > 0
                    bulk_disk_serial = v.bulk_disk_gb > 0 ? substr("${k}-data", 0, 20) : null
                  }
                }
              }
            },
            {
              ai_monitoring_host = {
                hosts = {
                  "mini-pc-ai" = {
                    ansible_host = local.mini_pc_ip
                    service_fqdn = "ai.${var.domain_name}"
                  }
                }
              }
            }
          )
        }
      }
    }
  })
}

resource "local_file" "ansible_services_vars" {
  filename = "${path.module}/../../../ansible/inventory/home/group_vars/all/vars.yml"
  file_permission = "0644"
  content = yamlencode({
    domain_name            = var.domain_name
    caddy_step_ca_acme_url = "https://step-ca.${var.domain_name}:9000/acme/acme/directory"
    all_services           = local.exported_caddy_services
  })
}

resource "local_file" "docs_ip_table" {
  filename = "${path.module}/../../../../docs/generated/ip_table.adoc"
  content  = <<-EOT
// DIESE DATEI WIRD AUTOMATISCH VON TERRAFORM GENERIERT - NICHT MANUELL BEARBEITEN!

.Automatisch generierte Infrastruktur- und IP-Übersicht (Stand: Terraform State)
[cols="2,1,1,1,2,1,1",options="header"]
|===

|Dienst / VM |VM-ID |IP-Adresse |VLAN |Split-Horizon FQDN |Extern |mTLS

%{for k, v in var.services~}
|${v.name} (`${v.role}`)
|${v.vm_id}
|`${v.ip_address}`
|${coalesce(v.vlan_id, 1)}
|${v.subdomain != null ? "`${v.subdomain}.${var.domain_name}`" : (k == "step_ca" ? "`step-ca.${var.domain_name}:9000`" : "–")}
|${v.expose_external ? "Ja (DMZ)" : "Nein"}
|${v.mtls ? "Pflicht" : "Nein"}

%{endfor~}
|===
EOT
}
