resource "local_file" "ansible_inventory" {
  # Exakter Pfad aus deiner ansible.cfg!
  filename = "${path.module}/../../../ansible/inventory/home/hosts.yml"
  content = yamlencode({
    all = {
      vars = {
        ansible_user = "ansible" # Überschreibt 'deploy' aus ansible.cfg passend zu deinem Cloud-Init
      }
      children = {
        ca_servers = {
          hosts = {
            (var.services["step_ca"].name) = {
              ansible_host = var.services["step_ca"].ip_address
              step_ca_dns  = "${var.services["step_ca"].name}.intern.${var.domain_name}"
            }
          }
        }
        # Passt direkt zu 'hosts: proxies' in deiner site.yml & 'hosts: caddy_dmz' in ahutdown_dmz.yml
        proxies = {
          children = {
            caddy_dmz = {
              hosts = {
                (var.services["dmz_caddy"].name) = {
                  ansible_host    = var.services["dmz_caddy"].ip_address
                  caddy_role_type = "dmz"
                }
              }
            }
            caddy_internal = {
              hosts = {
                (var.services["internal_caddy"].name) = {
                  ansible_host    = var.services["internal_caddy"].ip_address
                  caddy_role_type = "internal"
                }
              }
            }
          }
        }
        # Passt direkt zu 'hosts: app_servers' und deinen Einzel-Plays in site.yml
        app_servers = {
          children = {
            for k, v in local.proxied_services : (v.role) => {
              hosts = {
                (v.name) = {
                  ansible_host     = v.ip_address
                  service_fqdn     = "${v.subdomain}.${var.domain_name}"
                  has_bulk_storage = v.bulk_disk_gb > 0
                  bulk_disk_serial = v.bulk_disk_gb > 0 ? "${k}-data" : null
                }
              }
            }
          }
        }
      }
    }
  })
}
