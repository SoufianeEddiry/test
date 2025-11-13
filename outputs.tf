output "vm_id" {
  description = "The ID of the created VM"
  value       = proxmox_vm_qemu.vm.vmid
}

output "vm_name" {
  description = "The name of the created VM"
  value       = proxmox_vm_qemu.vm.name
}

output "vm_ip_address" {
  description = "The IP address of the VM (from QEMU agent)"
  value       = proxmox_vm_qemu.vm.default_ipv4_address
}

output "vm_ssh_host" {
  description = "The SSH host for the VM"
  value       = proxmox_vm_qemu.vm.ssh_host
}

output "vm_ssh_port" {
  description = "The SSH port for the VM"
  value       = proxmox_vm_qemu.vm.ssh_port
}

output "vm_resource" {
  description = "The full VM resource object"
  value       = proxmox_vm_qemu.vm
  sensitive   = true
}
