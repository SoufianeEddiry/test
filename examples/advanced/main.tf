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

module "advanced_vm" {
  source = "../.."

  target_node = var.proxmox_node
  vm_name     = "advanced-vm"
  vm_id       = 100
  description = "VM avec configuration avancée"
  clone       = "ubuntu-cloud-template"
  full_clone  = true

  # CPU et mémoire
  cores   = 4
  sockets = 1
  cpu     = "host"
  memory  = 8192
  balloon = 4096

  # Plusieurs disques
  disk = [
    {
      type     = "scsi"
      storage  = "local-lvm"
      size     = "50G"
      format   = "raw"
      cache    = "writeback"
      backup   = true
      iothread = 1
      ssd      = 1
    },
    {
      type    = "scsi"
      storage = "local-lvm"
      size    = "100G"
      format  = "raw"
      cache   = "writeback"
      backup  = true
      ssd     = 1
    }
  ]

  # Plusieurs interfaces réseau
  network = [
    {
      model    = "virtio"
      bridge   = "vmbr0"
      tag      = 10
      firewall = true
    },
    {
      model  = "virtio"
      bridge = "vmbr1"
      tag    = 20
    }
  ]

  # Configuration système
  os_type  = "cloud-init"
  bootdisk = "scsi0"
  scsihw   = "virtio-scsi-pci"
  onboot   = true
  agent    = 1

  # Cloud-init
  ipconfig0    = "ip=192.168.1.100/24,gw=192.168.1.1"
  nameserver   = "8.8.8.8 8.8.4.4"
  searchdomain = "example.local"
  ciuser       = "admin"
  sshkeys      = file("~/.ssh/id_rsa.pub")

  # Métadonnées
  tags       = "terraform;production;web"
  protection = true
  startup    = "order=1,up=30,down=60"

  automatic_reboot = true
}

output "vm_id" {
  value = module.advanced_vm.vm_id
}

output "vm_name" {
  value = module.advanced_vm.vm_name
}

output "vm_ip" {
  value = module.advanced_vm.vm_ip_address
}
