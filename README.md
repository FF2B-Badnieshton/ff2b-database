# FF2B - Base de Données

Ce dépôt contient la modélisation, le schéma physique SQL et la documentation technique de la base de données relationnelle centrale de la **Fédération Française de Badnieshton (FF2B)**.

Cette infrastructure constitue le socle unique d'information pour l'ensemble des services numériques de la fédération (gestion des personnes, licences, compétitions, cotisations, commissions).

---

## Choix Technologiques & Architecture - **SGBD**

- **PostgreSQL 18**
- **Sqitch**

---

## Guide de Déploiement & Initialisation Rapide

### Prérequis

- Une instance **PostgreSQL** installée localement ou sur un serveur (ex: Docker, Supabase, Neon ou VPS OVH).
- Sqitch installé sur le système (Linux recommandé ou voir [ici](https://sqitch.org/download/) )

### 1. Cloner le dépôt

```
git clone https://github.com/FF2B-Badnieshton/ff2b-database.git
cd ff2b-database
```

### 2. Créer la base de données

```bash
createdb -h localhost -U postgres ff2b
```

### 3. Déployer le schéma avec Sqitch

```bash
sqitch deploy --verify db:pg://postgres:MOT_DE_PASSE@localhost:5432/ff2b
```

Tout le schéma est dans un seul change, `baseline`. Une évolution s'ajoute ensuite dans un **nouveau change** : `baseline` ne se modifie plus dès qu'il est déployé en staging ou en production.

Pour plus d'informations sur **Sqitch**, allez voir le fichier *How to use Sqitch.md* ou directement la [documentation officielle](https://sqitch.org/docs/).

### 4. Ajouter les données de référence

La migration ne pose que les statuts réservés (personnes et comptes). Les rôles, les permissions, les saisons et les communes viennent des seeds de `ff2b-api` (`pnpm db:seed`).

### 5. Tester les règles métier

```bash
psql -X -v ON_ERROR_STOP=1 -h localhost -U postgres -d ff2b -f tests/baseline.sql
```

Les tests s'exécutent dans une transaction annulée à la fin : ils ne laissent rien en base. GitHub Actions les lance sur chaque PR.

---

## Déployer en staging et en production

Un merge dans `main` ne déploie rien. PostgreSQL n'est pas joignable de l'extérieur : le déploiement se lance sur le serveur de la base, avec la commande installée par `ff2b-infra`. Elle sauvegarde la base avant de la migrer.

```bash
sudo ff2b-migrate             # dernière version de main
sudo ff2b-migrate <commit>    # un commit précis de main
```

Commencer par le staging, puis lancer **le même commit** en production.

**Auteur / Lead Architecte BDD :** Alexandre

**Organisme :** Fédération Française de Badnieshton (FF2B)
