module "service_stack" {
  source = "../../modules/service_stack"

  proxmox_node      = var.proxmox_node
  template_vm_id    = var.template_vm_id
  fast_datastore_id = var.fast_datastore_id
  bulk_datastore_id = var.bulk_datastore_id


  user_data_file_id = "local:snippets/ansible-user.yaml"

  services = var.services

}
