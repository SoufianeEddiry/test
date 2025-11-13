# Terraform Proxmox VM Module

Un module Terraform pour créer et gérer des machines virtuelles sur Proxmox VE.

## Prérequis

- Terraform >= 1.0
- Provider Proxmox (telmate/proxmox) >= 2.9.0
- Accès à un cluster Proxmox VE
- Template cloud-init configuré (recommandé)

## Fonctionnalités

- Création de VMs à partir de templates (clonage complet ou lié)
- Configuration CPU, mémoire et disques personnalisable
- Support de multiples interfaces réseau
- Configuration cloud-init intégrée
- Support des tags et protection contre la suppression
- Configuration QEMU guest agent
- Ordre de démarrage personnalisable

## Utilisation

### Exemple basique

```hcl
module "proxmox_vm" {
  source = "./terraform-proxmox-vm-module"

  target_node = "pve-node1"
  vm_name     = "my-vm"
  clone       = "ubuntu-cloud-template"

  cores  = 2
  memory = 4096

  ipconfig0 = "ip=192.168.1.100/24,gw=192.168.1.1"
  ciuser    = "ubuntu"
  sshkeys   = file("~/.ssh/id_rsa.pub")
}
```

### Exemple avancé avec plusieurs disques et interfaces réseau

```hcl
module "proxmox_vm" {
  source = "./terraform-proxmox-vm-module"

  target_node = "pve-node1"
  vm_name     = "production-vm"
  vm_id       = 100
  description = "VM de production"
  clone       = "ubuntu-cloud-template"
  full_clone  = true

  cores   = 4
  sockets = 1
  memory  = 8192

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
      size    = "100G"
      format  = "raw"
      cache   = "writeback"
      backup  = true
    }
  ]

  network = [
    {
      model  = "virtio"
      bridge = "vmbr0"
      tag    = 10
    },
    {
      model  = "virtio"
      bridge = "vmbr1"
      tag    = 20
    }
  ]

  ipconfig0    = "ip=192.168.1.100/24,gw=192.168.1.1"
  nameserver   = "8.8.8.8"
  searchdomain = "local"
  ciuser       = "admin"
  sshkeys      = file("~/.ssh/id_rsa.pub")

  tags       = "terraform;production;web"
  onboot     = true
  protection = true
}
```

## Variables d'entrée

| Nom | Description | Type | Défaut | Requis |
|-----|-------------|------|--------|--------|
| target_node | Nom du nœud Proxmox | string | - | Oui |
| vm_name | Nom de la VM | string | - | Oui |
| vm_id | ID de la VM | number | null | Non |
| description | Description de la VM | string | "" | Non |
| clone | Nom du template à cloner | string | null | Non |
| full_clone | Effectuer un clone complet | bool | true | Non |
| cores | Nombre de cœurs CPU | number | 2 | Non |
| sockets | Nombre de sockets CPU | number | 1 | Non |
| cpu | Type de CPU | string | "host" | Non |
| memory | Mémoire en MB | number | 2048 | Non |
| balloon | Mémoire minimum pour ballooning | number | 0 | Non |
| disk | Configuration des disques | list(object) | Voir ci-dessous | Non |
| network | Configuration réseau | list(object) | Voir ci-dessous | Non |
| os_type | Type d'OS | string | "cloud-init" | Non |
| bootdisk | Disque de démarrage | string | "scsi0" | Non |
| scsihw | Type de contrôleur SCSI | string | "virtio-scsi-pci" | Non |
| onboot | Démarrer au boot | bool | true | Non |
| agent | Activer QEMU agent | number | 1 | Non |
| tablet | Activer le périphérique tablet | bool | true | Non |
| ipconfig0 | Configuration IP | string | "ip=dhcp" | Non |
| nameserver | Serveur(s) DNS | string | "" | Non |
| searchdomain | Domaine de recherche DNS | string | "" | Non |
| ciuser | Utilisateur cloud-init | string | "" | Non |
| cipassword | Mot de passe cloud-init | string | "" | Non |
| sshkeys | Clés SSH publiques | string | "" | Non |
| tags | Tags (séparés par ;) | string | "" | Non |
| protection | Protection contre suppression | bool | false | Non |
| startup | Ordre de démarrage | string | "" | Non |
| automatic_reboot | Redémarrage automatique | bool | true | Non |

### Configuration des disques (disk)

```hcl
disk = [{
  type     = "scsi"           # Type: scsi, virtio, ide, sata
  storage  = "local-lvm"      # Nom du storage Proxmox
  size     = "32G"            # Taille du disque
  format   = "raw"            # Format: raw, qcow2
  cache    = "none"           # Cache mode: none, writeback, writethrough
  backup   = true             # Inclure dans les backups
  iothread = 0                # Activer iothread (0 ou 1)
  discard  = null             # Discard: ignore, on
  ssd      = 0                # Émuler un SSD (0 ou 1)
}]
```

### Configuration réseau (network)

```hcl
network = [{
  model     = "virtio"        # Modèle: virtio, e1000, rtl8139
  bridge    = "vmbr0"         # Bridge réseau
  tag       = -1              # VLAN tag (-1 pour aucun)
  firewall  = false           # Activer le firewall
  rate      = 0               # Limite de bande passante (0 = illimité)
  queues    = 0               # Nombre de queues (0 = auto)
  link_down = false           # Lien désactivé au démarrage
}]
```

## Sorties (Outputs)

| Nom | Description |
|-----|-------------|
| vm_id | ID de la VM créée |
| vm_name | Nom de la VM créée |
| vm_ip_address | Adresse IP de la VM (via QEMU agent) |
| vm_ssh_host | Hôte SSH de la VM |
| vm_ssh_port | Port SSH de la VM |
| vm_resource | Objet complet de la ressource VM (sensible) |

## Configuration du provider Proxmox

Avant d'utiliser ce module, configurez le provider Proxmox dans votre fichier principal :

```hcl
terraform {
  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = ">= 2.9.0"
    }
  }
}

provider "proxmox" {
  pm_api_url      = "https://proxmox.example.com:8006/api2/json"
  pm_user         = "terraform@pve"
  pm_password     = var.proxmox_password
  pm_tls_insecure = true

  # Ou utiliser un token API
  # pm_api_token_id     = "terraform@pve!mytoken"
  # pm_api_token_secret = var.proxmox_token_secret
}
```

## Exemples d'utilisation

Consultez le dossier `examples/` pour des exemples complets d'utilisation.

## Préparer un template cloud-init

Pour utiliser ce module efficacement, il est recommandé de créer un template cloud-init :

1. Télécharger une image cloud (Ubuntu, Debian, etc.)
2. Créer une VM template avec cloud-init configuré
3. Configurer le QEMU guest agent
4. Convertir la VM en template dans Proxmox

Exemple pour Ubuntu :

```bash
# Sur le nœud Proxmox
wget https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img
qm create 9000 --memory 2048 --net0 virtio,bridge=vmbr0 --scsihw virtio-scsi-pci
qm set 9000 --scsi0 local-lvm:0,import-from=/path/to/jammy-server-cloudimg-amd64.img
qm set 9000 --ide2 local-lvm:cloudinit
qm set 9000 --boot order=scsi0
qm set 9000 --serial0 socket --vga serial0
qm set 9000 --agent enabled=1
qm template 9000
```

## Licence

MIT

## Auteur

Créé avec Terraform et Proxmox VE
