output "vm_id" {
  description = "VM-ID der Test-VM"
  value       = proxmox_virtual_environment_vm.test_vm.vm_id
}

output "vm_name" {
  description = "Name der Test-VM"
  value       = proxmox_virtual_environment_vm.test_vm.name
}
