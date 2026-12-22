![CI](https://github.com/Yazid-aa/pfa-devsecops/actions/workflows/ci.yml/badge.svg)
# Chaîne DevSecOps « Policy-as-Code » pour une infrastructure hybride

```mermaid
flowchart LR
    DEV[Developpeur] -->|git push| GH[GitHub]
    GH --> CI[Pipeline CI]
    CI --> P[Conftest Rego]
    CI --> T[Trivy]
    P --> OK{Conforme ?}
    T --> OK
    OK -->|non| STOP[Pipeline bloque]
    OK -->|oui| DEP[Deploiement]
    DEP --> TF[Terraform] --> CLOUD[Site cloud simule]
    DEP --> AN[Ansible] --> ONP[Site on-premise VM]
    CLOUD --> PROM[Prometheus]
    ONP --> PROM
    PROM --> AM[Alertmanager] --> REM[Script de remediation]
    REM -->|redemarrage| CLOUD
    REM -->|redemarrage SSH| ONP
    PROM --> GRA[Grafana]
```

Projet de fin d'année (PFA) : conception et mise en œuvre d'une chaîne DevSecOps
« Policy-as-Code » pour le déploiement sécurisé et la supervision automatisée
d'une infrastructure hybride (cloud public + on-premise).

## Architecture

| Couche | Outil | Rôle |
|---|---|---|
| Application | Flask + Docker | API de démonstration exposant `/health` et `/metrics` |
| CI/CD | GitHub Actions | Exécute les contrôles à chaque push |
| Scans de sécurité | Trivy | Secrets, vulnérabilités, mauvaises configurations |
| Policy-as-Code | Conftest (OPA/Rego) | Règles de conformité bloquantes |
| IaC cloud | Terraform (provider Docker) | « Cloud public » simulé localement |
| IaC on-premise | Ansible | Déploiement sur la VM VirtualBox |
| Supervision | Prometheus + Grafana | Métriques et tableaux de bord des deux sites |
| Alerting | Alertmanager | Relais des alertes |
| Remédiation | Script Python (webhook) | Redémarrage automatique du site en panne |

## Structure du dépôt

```text
.
├── app/                  # Application Flask + Dockerfile
├── policies/             # Règles Rego (Policy-as-Code)
├── infra/
│   ├── terraform/        # Cloud simulé (réseau + conteneur)
│   └── ansible/          # Déploiement de la VM on-premise
├── monitoring/           # Prometheus, Alertmanager, Grafana
├── remediation/          # Script de remédiation automatique
├── tests/bad/            # Dockerfile non conforme (test des règles)
├── docs/captures/        # Captures de preuve pour le rapport
├── .github/workflows/    # Pipeline CI
└── docker-compose.yml    # Lancement local de l'application
```

## Règles Policy-as-Code

| # | Cible | Règle |
|---|---|---|
| 1 | Dockerfile | Tag `latest` interdit |
| 2 | Dockerfile | Tag explicite obligatoire |
| 3 | Dockerfile | Utilisateur non-root obligatoire |
| 4 | Docker Compose | Mode `privileged` interdit |
| 5 | Docker Compose | `network_mode: host` interdit |
| 6 | Plan Terraform | Conteneur privilégié interdit |
| 7 | Plan Terraform | Exposition du port SSH (22) interdite |

## Pipeline CI

Chaque push déclenche quatre jobs :

1. **Policy-as-Code (Conftest)** : règles sur le Dockerfile et le Compose.
2. **Policy-as-Code (Terraform + Compose supervision + tests)** : règles sur le plan Terraform, et vérification qu'un Dockerfile non conforme est bien rejeté.
3. **Scan du dépôt (Trivy)** : secrets, vulnérabilités, mauvaises configurations.
4. **Build + scan de l'image** : exécuté seulement si les trois précédents passent.

Une violation bloque la chaîne avant tout déploiement.

## Utilisation

### Application en local
```bash
docker compose up -d --build
curl http://localhost:5000/health
```

### Tester les règles
```bash
docker run --rm -v $(pwd):/project openpolicyagent/conftest test app/Dockerfile -p policies --namespace dockerfile
```

### Cloud simulé (Terraform)
```bash
cd infra/terraform
terraform init && terraform plan -out=plan.out
terraform show -json plan.out > plan.json
terraform apply plan.out
```

### Site on-premise (Ansible)
```bash
cd infra/ansible
ansible-playbook -i inventory.ini deploy.yml
```

### Supervision et remédiation
```bash
cd monitoring && docker compose up -d
cd .. && python3 remediation/webhook.py
```

Interfaces : Prometheus `:9090`, Alertmanager `:9093`, Grafana `:3000`.

## Limites

- Le cloud public est simulé (Docker via Terraform) faute de moyen de paiement ; l'architecture est transposable à AWS ou Azure en changeant le provider.
- Le pipeline valide le code mais le déploiement est lancé manuellement après validation.
- Pas de gestion de secrets dédiée (Vault) ni de GitOps.

## Perspectives

Déploiement réel sur AWS/Azure, Vault, ArgoCD, Kubernetes avec Kyverno/Gatekeeper, signature des images (Cosign), SBOM, SIEM.
