# Environnement de développement — ForgeRoster

L'environnement se lance avec Docker Compose. Il démarre l'application complète sur n'importe quel poste, sans installer Node.js ni PostgreSQL.

## Démarrage

1. Copier `.env.example` en `.env` et renseigner les valeurs.
2. Lancer la commande suivante à la racine du dépôt :

```bash
docker compose up --build
```

| Service | Adresse |
|---|---|
| Application | http://localhost:4200 |
| API | http://localhost:3000/api/health |
| Adminer | http://localhost:8080 |

Pour repartir d'une base vide, supprimer le volume :

```bash
docker compose down -v
```

## Services

| Service | Image | Rôle |
|---|---|---|
| `frontend` | `Dockerfile.dev` | Sert l'application Angular et la recharge à chaque modification |
| `api` | `Dockerfile.dev` | Exécute l'API Express et la redémarre à chaque modification |
| `db` | `postgres:18-alpine` | Stocke les données |
| `adminer` | `adminer:5` | Permet de consulter la base depuis le navigateur |

## Communication entre les services

```mermaid
flowchart LR
    N["Navigateur"] -- "4200" --> F["frontend"]
    N -- "3000" --> A["api"]
    N -- "8080" --> D["adminer"]
    A -- "db:5432" --> B[("db")]
    D -- "db:5432" --> B
```

Docker Compose relie les services sur un même réseau, où chacun est joignable par son nom. L'API contacte donc la base à l'adresse `db`, et non `localhost`.

Le frontend tourne dans le navigateur : c'est le navigateur qui appelle l'API, par le port 3000 ouvert sur le poste.

`api` et `adminer` attendent que `db` réponde à son contrôle de santé avant de démarrer.

## Volumes

- **`db-data`** : conserve les données de la base quand les conteneurs sont arrêtés.
- **`backend/src` et `frontend/src`** : relient le code du poste aux conteneurs, pour que les modifications soient prises en compte sans reconstruire l'image. Sous Windows, les fichiers montés ne signalent pas leurs modifications au conteneur : le frontend (`--poll 1000`) et l'API (`CHOKIDAR_USEPOLLING`) vérifient donc les fichiers à intervalle régulier.
- **`backend/prisma`** : relie le schéma et les migrations Prisma au conteneur `api`.

## Migrations

Au démarrage, le conteneur `api` applique les migrations en attente (`prisma migrate deploy`) avant de lancer l'API. Une base neuve reçoit ainsi toute sa structure, une base existante seulement les migrations qui lui manquent.

Pour créer une migration après une modification du schéma : `npm run db:migrate -w backend`, depuis le poste.

## Jeu de données de test

Le script `backend/prisma/seed.ts` remplit la base avec la faction Trench Pilgrims, sa liste de base et deux variantes, et crée deux comptes de test, un joueur et un administrateur. Il peut être relancé sans créer de doublon.

| Commande, depuis le poste | Effet |
|---|---|
| `npm run db:seed -w backend` | Ajoute ou met à jour le jeu de données de test |
| `npm run db:reset -w backend` | Vide la base, rejoue toutes les migrations puis le jeu de données : la base revient à son état de test |

`db:reset` efface toutes les données de la base visée. Il ne sert que sur la base de développement.

## Variables d'environnement

| Variable | Rôle |
|---|---|
| `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` | Compte et base PostgreSQL, repris pour construire `DATABASE_URL` |
| `DATABASE_URL` | Adresse de la base pour Prisma lancé depuis le poste (`localhost`). Dans le conteneur `api`, Docker Compose la fournit avec l'adresse `db` |
| `SEED_PLAYER_*`, `SEED_ADMIN_*` | E-mail, pseudo et mot de passe des comptes de test créés par le jeu de données |
| `PRIMENG_LICENSE_KEY` | Clé de licence PrimeNG |

Le fichier `.env` reste hors du dépôt. Seul `.env.example` est partagé, sans valeur sensible.
