variable "target_node" {
  description = "The name of the Proxmox node to create the VM on"
  type        = string
}

variable "vm_name" {
  description = "The name of the VM"
  type        = string
}

variable "vm_id" {
  description = "The ID of the VM (optional, Proxmox will auto-assign if not provided)"
  type        = number
  default     = null
}

variable "description" {
  description = "Description of the VM"
  type        = string
  default     = ""
}

variable "clone" {
  description = "The name of the template to clone"
  type        = string
  default     = null
}

variable "full_clone" {
  description = "Whether to perform a full clone or linked clone"
  type        = bool
  default     = true
}

variable "cores" {
  description = "Number of CPU cores"
  type        = number
  default     = 2
}

variable "sockets" {
  description = "Number of CPU sockets"
  type        = number
  default     = 1
}

variable "cpu" {
  description = "CPU type"
  type        = string
  default     = "host"
}

variable "memory" {
  description = "Amount of memory in MB"
  type        = number
  default     = 2048
}

variable "balloon" {
  description = "Minimum memory for ballooning in MB (0 to disable)"
  type        = number
  default     = 0
}

variable "disk" {
  description = "Disk configuration"
  type = list(object({
    type    = string
    storage = string
    size    = string
    format  = optional(string, "raw")
    cache   = optional(string, "none")
    backup  = optional(bool, true)
    iothread = optional(number, 0)
    discard = optional(string, null)
    ssd     = optional(number, 0)
  }))
  default = [{
    type    = "scsi"
    storage = "local-lvm"
    size    = "32G"
    format  = "raw"
    cache   = "none"
    backup  = true
    iothread = 0
    discard = null
    ssd     = 0
  }]
}

variable "network" {
  description = "Network configuration"
  type = list(object({
    model   = string
    bridge  = string
    tag     = optional(number, -1)
    firewall = optional(bool, false)
    rate    = optional(number, 0)
    queues  = optional(number, 0)
    link_down = optional(bool, false)
  }))
  default = [{
    model   = "virtio"
    bridge  = "vmbr0"
    tag     = -1
    firewall = false
    rate    = 0
    queues  = 0
    link_down = false
  }]
}

variable "os_type" {
  description = "Operating system type"
  type        = string
  default     = "cloud-init"
}

variable "bootdisk" {
  description = "Boot disk device"
  type        = string
  default     = "scsi0"
}

variable "scsihw" {
  description = "SCSI controller type"
  type        = string
  default     = "virtio-scsi-pci"
}

variable "onboot" {
  description = "Start VM on boot"
  type        = bool
  default     = true
}

variable "agent" {
  description = "Enable QEMU guest agent (1 = enabled, 0 = disabled)"
  type        = number
  default     = 1
}

variable "tablet" {
  description = "Enable tablet device"
  type        = bool
  default     = true
}

variable "ipconfig0" {
  description = "IP configuration for first network interface (e.g., 'ip=dhcp' or 'ip=192.168.1.100/24,gw=192.168.1.1')"
  type        = string
  default     = "ip=dhcp"
}

variable "nameserver" {
  description = "DNS nameserver(s)"
  type        = string
  default     = ""
}

variable "searchdomain" {
  description = "DNS search domain"
  type        = string
  default     = ""
}

variable "ciuser" {
  description = "Cloud-init user"
  type        = string
  default     = ""
}

variable "cipassword" {
  description = "Cloud-init password"
  type        = string
  sensitive   = true
  default     = ""
}

variable "sshkeys" {
  description = "SSH public keys for cloud-init (newline separated)"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags for the VM (semicolon separated)"
  type        = string
  default     = ""
}

variable "protection" {
  description = "Enable protection against accidental deletion"
  type        = bool
  default     = false
}

variable "startup" {
  description = "Startup/shutdown order"
  type        = string
  default     = ""
}

variable "automatic_reboot" {
  description = "Automatically reboot the VM when configuration requires it"
  type        = bool
  default     = true
}
