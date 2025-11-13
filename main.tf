resource "proxmox_vm_qemu" "vm" {
  # Node and VM basic settings
  target_node = var.target_node
  name        = var.vm_name
  vmid        = var.vm_id
  desc        = var.description

  # Clone settings (if using a template)
  clone      = var.clone
  full_clone = var.full_clone

  # CPU settings
  cores   = var.cores
  sockets = var.sockets
  cpu     = var.cpu

  # Memory settings
  memory  = var.memory
  balloon = var.balloon

  # Disk configuration
  dynamic "disk" {
    for_each = var.disk
    content {
      type    = disk.value.type
      storage = disk.value.storage
      size    = disk.value.size
      format  = disk.value.format
      cache   = disk.value.cache
      backup  = disk.value.backup
      iothread = disk.value.iothread
      discard = disk.value.discard
      ssd     = disk.value.ssd
    }
  }

  # Network configuration
  dynamic "network" {
    for_each = var.network
    content {
      model     = network.value.model
      bridge    = network.value.bridge
      tag       = network.value.tag
      firewall  = network.value.firewall
      rate      = network.value.rate
      queues    = network.value.queues
      link_down = network.value.link_down
    }
  }

  # OS and boot settings
  os_type  = var.os_type
  bootdisk = var.bootdisk
  scsihw   = var.scsihw
  onboot   = var.onboot

  # QEMU agent
  agent = var.agent

  # Tablet device
  tablet = var.tablet

  # Cloud-init configuration
  ipconfig0    = var.ipconfig0
  nameserver   = var.nameserver != "" ? var.nameserver : null
  searchdomain = var.searchdomain != "" ? var.searchdomain : null
  ciuser       = var.ciuser != "" ? var.ciuser : null
  cipassword   = var.cipassword != "" ? var.cipassword : null
  sshkeys      = var.sshkeys != "" ? var.sshkeys : null

  # Tags and protection
  tags       = var.tags != "" ? var.tags : null
  protection = var.protection

  # Startup order
  startup = var.startup != "" ? var.startup : null

  # Automatic reboot
  automatic_reboot = var.automatic_reboot

  # Lifecycle management
  lifecycle {
    ignore_changes = [
      network,
    ]
  }
}
