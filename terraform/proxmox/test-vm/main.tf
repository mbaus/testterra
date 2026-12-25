data "local_file" "ssh_public_key" {
  filename = pathexpand(var.ssh_public_key_path)
}

resource "proxmox_download_file" "ubuntu_cloud_image" {
  content_type = "import"
  datastore_id = "local"
  node_name    = var.proxmox_node_name

  url       = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  file_name = "ubuntu-24.04-server-cloudimg-amd64.qcow2"
}

resource "proxmox_virtual_environment_file" "ubuntu_cloud_init" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = var.proxmox_node_name

  source_raw {
    file_name = "ubuntu-cloud-init.yaml"
    data      = <<-EOF
      #cloud-config
      package_update: true
      packages:
        - qemu-guest-agent
      runcmd:
        - systemctl enable --now qemu-guest-agent
      EOF
  }
}

resource "proxmox_virtual_environment_vm" "test_vm" {
  name      = "tf-test-ubuntu"
  node_name = var.proxmox_node_name
  vm_id     = var.vm_id
  keyboard_layout = "de"

  description = "Terraform-Test-VM; verwaltet durch Terraform"

  # Der Agent ist zunächst aus. Nicht jedes Cloud-Image enthält
  # den QEMU Guest Agent vorinstalliert.
  agent {
    enabled = true
  }

  cpu {
    cores = 2
  }

  memory {
    dedicated = 2048
  }

  disk {
    datastore_id = "local-zfs"
    import_from  = proxmox_download_file.ubuntu_cloud_image.id
    interface    = "scsi0"
    size         = 20
  }

  initialization {
    # Cloud-Init-Datenträger ebenfalls auf local-zfs ablegen.
    datastore_id = "local-zfs"
     # user_data_file_id = proxmox_virtual_environment_file.ubuntu_cloud_init.id

    user_account {
      username = "ubuntu"
      keys     = [trimspace(data.local_file.ssh_public_key.content)]
    }

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
    vlan_id = 80
    # Kein vlan_id: für VM die ins Verwaltungs netz gehören. 
  }

  operating_system {
    type = "l26"
  }

  # Schutz vor versehentlichem Löschen über Terraform.
  lifecycle {
    prevent_destroy = true
  }
}
