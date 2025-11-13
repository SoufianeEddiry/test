terraform {
  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = ">= 2.9.0"
    }
  }
}

provider "proxmox" {
  pm_api_url      = var.proxmox_api_url
  pm_user         = var.proxmox_user
  pm_password     = var.proxmox_password
  pm_tls_insecure = true
}

module "simple_vm" {
  source = "../.."

  target_node = var.proxmox_node
  vm_name     = "simple-vm"
  clone       = "ubuntu-cloud-template"

  cores  = 2
  memory = 2048

  ipconfig0 = "ip=dhcp"
  ciuser    = "ubuntu"
  sshkeys   = file("~/.ssh/id_rsa.pub")
}

output "vm_id" {
  value = module.simple_vm.vm_id
}

output "vm_ip" {
  value = module.simple_vm.vm_ip_address
}
