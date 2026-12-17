# Diagramme de séquence — Calculer les probabilités de réussite

Le cas détaillé est « Calculer les probabilités de réussite » : c'est la fonctionnalité principale de ForgeRoster, celle qui répond à la problématique du projet. Le diagramme montre dans quel ordre les parties de l'application échangent, de l'ouverture du warband jusqu'à l'affichage des pourcentages.

![Diagramme de séquence du calcul de probabilités](sequence-calcul.svg)

## Participants

| Participant | Rôle dans ce scénario |
|---|---|
| Joueur | Ouvre son warband, puis choisit un combattant et une arme. |
| Page Warband Builder | Route Angular. Charge le warband et le confie au store. |
| Panneau calculateur | Composant Angular. Recueille la sélection et affiche les résultats. |
| Store (Signals) | État du builder. Réunit le profil, l'équipement et les règles spéciales dans des `computed()`. |
| Moteur de calcul (`shared`) | Fonctions pures, sans accès au réseau ni à la base. Calcule les probabilités. |
| Service Angular | Seul point d'échange avec l'API, avec `HttpClient`. |
| API Express | Middlewares d'authentification et de validation, contrôleur, puis service métier. |
| PostgreSQL | Stocke le warband, lu avec Prisma. |

## Déroulement

**1. Ouverture du warband.** Le warband est lu une seule fois depuis l'API. Le middleware contrôle le jeton et Zod valide l'identifiant avant que le service ne lise la base. Le service vérifie ensuite que le warband appartient au joueur : sinon, l'API répond 403 et le joueur voit un message d'accès refusé (FR-205, critère 4).

**2. Calcul des probabilités.** Le calcul se fait entièrement dans le navigateur. À chaque changement de combattant, d'arme ou du warband, le store réunit les données et appelle le moteur de `shared`. Le moteur annule les bonus et les malus par paires, puis énumère les combinaisons de dés. Le panneau affiche l'échec, le succès, le critique et la source de chaque modificateur (FR-302).

## Choix de modélisation

- **Aucun appel au serveur pendant le calcul.** C'est ce qui permet de répondre en moins de 200 ms (FR-302, critère 7). Le serveur n'intervient qu'au chargement du warband.
- **Le moteur est dans `shared`.** La vue adversaire réutilisera les mêmes fonctions pour simuler une confrontation (FR-403), sans réécrire le calcul.
- **Les middlewares, le contrôleur et le service backend sont regroupés** dans un seul participant « API Express », pour garder le diagramme lisible. Leur découpage est décrit dans [architecture.md](../architecture.md).
- **Le cas sans arme sélectionnée** n'est pas représenté : le panneau affiche alors un message invitant à choisir, sans lancer de calcul (FR-302, critère 8).
