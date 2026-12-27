resource "proxmox_virtual_environment_file" "user_data" {
  for_each = var.services

  content_type = "snippets"
  datastore_id = "local"
  node_name    = var.proxmox_node

  source_raw {
    data = templatefile("${path.module}/cloud-init.yaml.tftpl", {
      hostname = each.value.name
      # weitere Template-Werte bei Bedarf ergänzen
    })

    file_name = "cloud-init-${each.key}.yaml"
  }
}


resource "proxmox_virtual_environment_vm" "service" {
  for_each = var.services

  name      = each.value.name
  node_name = var.proxmox_node
  vm_id     = each.value.vm_id
  started   = each.value.started

  description = "Terraform-managed service: ${each.value.role}"

  clone {
    vm_id = var.template_vm_id
  }

  agent {
    enabled = true
  }

  cpu {
    cores = each.value.cores
  }

  memory {
    dedicated = each.value.memory_mb
  }

  # OS-Disk auf dem schnellen M.2-ZFS.
  disk {
    datastore_id = var.fast_datastore_id
    interface    = "scsi0"
    size         = each.value.disk_gb
  }

  # HDD-Daten-Disk nur für Services mit bulk_disk_gb > 0.
  # Die eindeutige Seriennummer dient Ansible zur Suche im Gast.
  dynamic "disk" {
    for_each = each.value.bulk_disk_gb > 0 ? [each.value.bulk_disk_gb] : []

    content {
      datastore_id = var.bulk_datastore_id
      interface    = "scsi1"
      size         = disk.value
      serial       = "${each.key}-data"
    }
  }

  initialization {
    user_data_file_id = proxmox_virtual_environment_file.user_data[each.key].id

    datastore_id = var.fast_datastore_id

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }

  network_device {
    bridge      = "vmbr0"
    model       = "virtio"
    mac_address = each.value.mac_address
    vlan_id     = each.value.vlan_id
  }

  operating_system {
    type = "l26"
  }

  lifecycle {
    prevent_destroy = true
  }
}
