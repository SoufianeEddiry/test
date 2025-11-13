# Exemple Avancé

Cet exemple montre comment créer une VM avec une configuration avancée incluant :

- Plusieurs disques
- Plusieurs interfaces réseau
- Configuration cloud-init complète
- Tags et protection
- Ordre de démarrage personnalisé

## Fonctionnalités démontrées

- **CPU et Mémoire** : 4 cores, 8GB RAM avec ballooning
- **Disques** : 2 disques SCSI (50GB système + 100GB données)
- **Réseau** : 2 interfaces sur des VLANs différents
- **Cloud-init** : IP statique, DNS, utilisateur personnalisé
- **Métadonnées** : Tags Terraform, protection contre suppression
- **Démarrage** : Ordre de boot configuré

## Utilisation

1. Copiez le fichier d'exemple :

```bash
cp terraform.tfvars.example terraform.tfvars
```

2. Modifiez `terraform.tfvars` avec vos valeurs

3. Initialisez et appliquez :

```bash
terraform init
terraform plan
terraform apply
```

## Configuration réseau

Cette configuration crée deux interfaces :
- **eth0** : VLAN 10 sur vmbr0 (192.168.1.100/24)
- **eth1** : VLAN 20 sur vmbr1

Assurez-vous que ces VLANs et bridges existent sur votre infrastructure Proxmox.
