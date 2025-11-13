# Exemple Simple

Cet exemple montre comment créer une VM simple avec les paramètres par défaut.

## Utilisation

1. Copiez le fichier `terraform.tfvars.example` vers `terraform.tfvars` et remplissez vos valeurs :

```bash
cp terraform.tfvars.example terraform.tfvars
```

2. Initialisez Terraform :

```bash
terraform init
```

3. Planifiez les changements :

```bash
terraform plan
```

4. Appliquez la configuration :

```bash
terraform apply
```

## Variables requises

- `proxmox_password` : Mot de passe de l'utilisateur Proxmox
- `proxmox_node` : Nom du nœud Proxmox (par défaut : "pve")

## Prérequis

- Un template cloud-init nommé "ubuntu-cloud-template" doit exister sur votre cluster Proxmox
- Accès SSH configuré avec une clé publique dans `~/.ssh/id_rsa.pub`
