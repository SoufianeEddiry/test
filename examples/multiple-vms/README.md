# Exemple Multiple VMs

Cet exemple montre comment créer une infrastructure complète avec plusieurs VMs :

- 3 serveurs web (scalable via variable)
- 1 serveur de base de données avec stockage étendu
- 1 load balancer

## Architecture

```
                    ┌─────────────────┐
                    │  Load Balancer  │
                    │  192.168.1.5    │
                    └────────┬────────┘
                             │
            ┌────────────────┼────────────────┐
            │                │                │
      ┌─────▼────┐     ┌────▼─────┐    ┌────▼─────┐
      │  Web-1   │     │  Web-2   │    │  Web-3   │
      │ .1.10    │     │ .1.11    │    │ .1.12    │
      └─────┬────┘     └────┬─────┘    └────┬─────┘
            │                │                │
            └────────────────┼────────────────┘
                             │
                      ┌──────▼───────┐
                      │  Database    │
                      │  192.168.1.20│
                      │  (Protected) │
                      └──────────────┘
```

## VMs créées

1. **Load Balancer** (lb-haproxy)
   - 2 cores, 2GB RAM
   - IP: 192.168.1.5
   - Démarrage automatique au boot

2. **Web Servers** (web-1, web-2, web-3)
   - 2 cores, 4GB RAM chacun
   - IPs: 192.168.1.10-12
   - Taggés: terraform, web, nginx

3. **Database Server** (db-primary)
   - 4 cores, 8GB RAM
   - IP: 192.168.1.20
   - 2 disques: 50GB système + 200GB données
   - Protection contre suppression activée
   - Taggé: terraform, database, postgresql

## Utilisation

1. Configurez vos variables :

```bash
cp terraform.tfvars.example terraform.tfvars
# Éditez terraform.tfvars
```

2. Ajustez le nombre de serveurs web si nécessaire dans `terraform.tfvars` :

```hcl
web_server_count = 5  # Par défaut: 3
```

3. Déployez l'infrastructure :

```bash
terraform init
terraform plan
terraform apply
```

4. Récupérez les IPs des VMs :

```bash
terraform output
```

## Outputs

- `web_server_ips` : Liste des IPs des serveurs web
- `db_server_ip` : IP du serveur de base de données
- `load_balancer_ip` : IP du load balancer

## Scaling

Pour ajouter ou retirer des serveurs web, modifiez simplement la variable `web_server_count` et réappliquez :

```bash
terraform apply -var="web_server_count=5"
```
