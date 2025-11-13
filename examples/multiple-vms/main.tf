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

# Serveur Web
module "web_servers" {
  source = "../.."
  count  = var.web_server_count

  target_node = var.proxmox_node
  vm_name     = "web-${count.index + 1}"
  clone       = "ubuntu-cloud-template"

  cores  = 2
  memory = 4096

  ipconfig0 = "ip=192.168.1.${10 + count.index}/24,gw=192.168.1.1"
  ciuser    = "ubuntu"
  sshkeys   = file("~/.ssh/id_rsa.pub")

  tags = "terraform;web;nginx"
}

# Serveur de base de données
module "db_server" {
  source = "../.."

  target_node = var.proxmox_node
  vm_name     = "db-primary"
  clone       = "ubuntu-cloud-template"

  cores  = 4
  memory = 8192

  disk = [
    {
      type    = "scsi"
      storage = "local-lvm"
      size    = "50G"
      format  = "raw"
      cache   = "writeback"
      backup  = true
      ssd     = 1
    },
    {
      type    = "scsi"
      storage = "local-lvm"
      size    = "200G"
      format  = "raw"
      cache   = "writeback"
      backup  = true
      ssd     = 1
    }
  ]

  ipconfig0 = "ip=192.168.1.20/24,gw=192.168.1.1"
  ciuser    = "ubuntu"
  sshkeys   = file("~/.ssh/id_rsa.pub")

  tags       = "terraform;database;postgresql"
  protection = true
}

# Load balancer
module "load_balancer" {
  source = "../.."

  target_node = var.proxmox_node
  vm_name     = "lb-haproxy"
  clone       = "ubuntu-cloud-template"

  cores  = 2
  memory = 2048

  ipconfig0 = "ip=192.168.1.5/24,gw=192.168.1.1"
  ciuser    = "ubuntu"
  sshkeys   = file("~/.ssh/id_rsa.pub")

  tags   = "terraform;loadbalancer;haproxy"
  onboot = true
}

output "web_server_ips" {
  value = [for vm in module.web_servers : vm.vm_ip_address]
}

output "db_server_ip" {
  value = module.db_server.vm_ip_address
}

output "load_balancer_ip" {
  value = module.load_balancer.vm_ip_address
}
