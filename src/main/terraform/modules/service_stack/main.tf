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

  # Der geklonte Template-Datenträger muss im Template vorbereitet sein.
  # Dieser Block setzt dessen Größe und M.2-ZFS-Datastore.
  disk {
    datastore_id = var.fast_datastore_id
    interface    = "scsi0"
    size         = each.value.disk_gb
  }

  # Große Nutzdaten auf HDD-ZFS. Bei 0 wird kein zusätzlicher Datenträger erzeugt.
  dynamic "disk" {
  for_each = each.value.bulk_disk_gb > 0 ? [each.value.bulk_disk_gb] : []

  content {
    datastore_id = var.bulk_datastore_id
    interface    = "scsi1"
    size         = disk.value

    # Eindeutig und höchstens 20 Zeichen; nur sichere Zeichen verwenden.
    serial = "${each.key}-data"
  }
}

  initialization {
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
