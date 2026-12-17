# ForgeRoster ⚔️

> **"Build your warband. Crush your enemy."**

Application Micro-SaaS de construction de warbands et de calcul de probabilités de combat pour Trench Crusade.

---

## Présentation du projet

**ForgeRoster** est une application web pensée pour la communauté Trench Crusade. Elle permet de :

- **Construire** des warbands avec interface drag-and-drop
- **Calculer automatiquement** les probabilités de réussite aux jets (pool de dés : succès / critique / échec)
- **Partager** ses warbands via un lien unique avec ses adversaires
- **Simuler** les confrontations avant une partie

---

## Le problème résolu

| Problème | Impact |
|----------|--------|
| Warbands construits manuellement (papier / Excel) | Grande majorité des joueurs concernés |
| Calcul de probabilité sur pool de dés fastidieux en partie | ~30 min perdues par session |
| Partage via screenshots non standardisés | Aucun outil dédié gratuit |

---

## Public cible

- **Joueurs réguliers** de Trench Crusade (25–40 ans, technophiles)
- **Joueurs de tournoi / campagne** cherchant des warbands validés et optimisés
- **Clubs & associations** de wargaming

---

## Fonctionnalités

### Fonctionnalité principale (MVP)

**Warband Builder + Calculateur de probabilités en temps réel**

- Interface de construction de warband par faction
- Base de données de combattants avec profil complet (Mouvement / Mêlée / Tir / Armure)
- Calcul automatique (système de pool de dés : on lance N dés, on retient les 2 meilleurs ou les 2 pires selon les modificateurs) :
  - Probabilité d'échec (somme des 2 dés retenus de 2 à 6)
  - Probabilité de succès (somme de 7 à 11)
  - Probabilité de succès critique (somme ≥ 12)
  - Effet des dés bonus/malus sur ces probabilités
  - Jet de blessure contre une cible : aucun effet, blessure légère, à terre, hors de combat
- Gestion du budget en Ducats (đ) (limite configurable)
- Visualisation temps réel dans le panneau latéral

### Fonctionnalités secondaires

| Fonctionnalité | Description |
|----------------|-------------|
| Partage par lien | Token unique, QR code, durée paramétrable |
| Vue adversaire | Warband en lecture seule + simulation de confrontation |
| Export PDF | Warband imprimable pour tournois/campagnes |
| Mes warbands | Sauvegarde, recherche et duplication |

---

## Stack technique

```
Frontend      →  Angular 22 + TypeScript · Signals · PrimeNG
Backend       →  Node.js + Express · REST API · JWT · Bcrypt · Zod
Base de données → PostgreSQL · Prisma ORM
Environnement →  Docker Compose (base, Adminer, API, frontend)
Déploiement   →  Vercel (front) · Railway (back + DB) · GitHub Actions
```

### Justification des choix

Détaillées dans le [cahier des charges technique](docs/01-contexte/cahier-des-charges.md#2-cahier-des-charges-technique). Résumé :

- **Angular** : maîtrise déjà acquise sur ce framework, structure en couches native (modules/services/composants), Signals suffisants pour l'état du warband sans dépendance externe type NgRx.
- **PrimeNG** : bibliothèque de composants Angular prête à l'emploi (Dialog, DataTable, Dropdown, Checkbox…) qui couvre directement les besoins des maquettes (popups ajout combattant/équipement/export, historique en tableau) sans reconstruire chaque composant à la main ; thème personnalisable par variables CSS pour appliquer la palette rouge/noir/gris du projet.
- **PostgreSQL** : données relationnelles indispensables (entités, FK, requêtes complexes).
- **Prisma** : ORM typé, cohérent avec un stack TypeScript de bout en bout.

---

## Architecture — MCD (résumé)

Détail complet, cardinalités et choix de modélisation : [docs/03-conception/mcd/mcd.md](docs/03-conception/mcd/mcd.md).

```
ACCOUNT       (1)   ─── creates ──────→ (n) WARBAND
WARBAND       (n)   ─── belongs to ───→ (1) FACTION
FACTION       (1)   ─── offers ───────→ (n) WARRIOR
SPECIAL_RULE  (n)   ─── reserved for ─→ (0,1) FACTION
WARRIOR       (1)   ─── instantiates ─→ (n) RECRUIT
WARBAND       (1)   ─── contains ─────→ (n) RECRUIT
WARBAND       (1)   ─── generates ────→ (n) SHARE_LINK
WARRIOR       (n)   ─── allows ───────→ (n) EQUIPMENT
RECRUIT       (n)   ─── carries ──────→ (n) EQUIPMENT
WARBAND       (n)   ─── applies ──────→ (n) SPECIAL_RULE
```

**Entités :**
- `ACCOUNT` — compte d'un joueur ou d'un administrateur (email, pseudo, rôle)
- `FACTION` — faction du jeu
- `WARRIOR` — combattant de référence du catalogue, avec son profil (Mouvement/Mêlée/Tir/Armure), sa catégorie, sa disponibilité et son coût en Ducats
- `EQUIPMENT` — arme, protection ou accessoire, avec son coût et son effet sur le profil
- `SPECIAL_RULE` — bonus ou malus applicable à un warband, réservé ou non à une faction
- `WARBAND` — bande de guerre d'un joueur (nom, budget en Ducats)
- `RECRUIT` — combattant du catalogue placé dans un warband (quantité, surnom, équipement porté)
- `SHARE_LINK` — lien de partage avec jeton et date d'expiration

**Note d'évolutivité :** `SPECIAL_RULE` est une entité autonome, reliée au warband par une association. Si des règles propres à un combattant sont ajoutées plus tard, il suffira d'une nouvelle association entre `RECRUIT` et `SPECIAL_RULE`, sans modifier l'existant.

---

## Diagramme de cas d'utilisation (résumé)

Diagramme et détail : [docs/03-conception/uml/cas-utilisation.md](docs/03-conception/uml/cas-utilisation.md).

**Acteurs :**
- **Joueur** (principal) : construit, équipe, sauvegarde et partage ses warbands
- **Adversaire** : consulte un warband partagé et simule une confrontation, sans compte
- **Administrateur** : gère le catalogue (factions, combattants, équipements, règles spéciales)

**Cas d'utilisation :**
1. Créer un compte, se connecter
2. Construire un warband
3. Équiper un combattant (`extend` de « Construire un warband »)
4. Associer des règles spéciales (`extend` de « Construire un warband »)
5. Calculer les probabilités de réussite
6. Partager un warband par lien
7. Exporter un warband en PDF
8. Gérer ses warbands sauvegardés
9. Consulter un warband partagé (Adversaire)
10. Simuler une confrontation (Adversaire, `extend` de la consultation)
11. Gérer le catalogue (Administrateur)

---

## Diagramme de séquence

Cas détaillé : le calcul des probabilités de réussite. Le warband est lu une fois depuis l'API, puis le calcul se fait dans le navigateur, sans appel au serveur. Diagramme et détail : [docs/03-conception/uml/sequence-calcul.md](docs/03-conception/uml/sequence-calcul.md).

---

## Wireframes et maquettes

Trois wireframes posent la structure des vues principales. Six maquettes couvrent sept vues : le partage et la vue adversaire sont dans le même fichier.

| Vue | Description |
|-----|-------------|
| **Warband Builder** | Layout 3 colonnes : factions / warband / calculateur |
| **Ajout de combattant** | Recherche + filtres + aperçu profil + calculateur détaillé |
| **Équipement d'un combattant** | Choix de l'équipement autorisé, coût déduit du budget |
| **Export PDF** | Warband imprimable |
| **Partage** | Génération du lien et du QR code |
| **Vue adversaire** | Consultation en lecture seule + simulation de confrontation |
| **Mes warbands** | Liste des warbands sauvegardés |

---

## User Journey

Parcours utilisateur modélisé pour préparer les entretiens utilisateurs sur les wireframes.  
Chaque note représente le **niveau de satisfaction ressenti** (1 = frustrant, 5 = fluide).

### Joueur — Construire et partager un warband

```mermaid
journey
  title Joueur — Construire et partager un warband
  section Découverte
    Entendre parler de ForgeRoster       : 3 : Joueur
    Visiter le site                      : 4 : Joueur
    Créer un compte                      : 4 : Joueur
  section Construction du warband
    Choisir une faction                  : 5 : Joueur
    Rechercher un combattant dans le catalogue : 4 : Joueur
    Ajouter un combattant au warband     : 5 : Joueur
    Vérifier le budget de Ducats         : 5 : Joueur
    Ajuster la composition               : 4 : Joueur
  section Calcul des probabilités
    Sélectionner un combattant attaquant : 5 : Joueur
    Lire les probabilités (succès/critique/échec) : 5 : Joueur
    Comparer plusieurs combinaisons      : 4 : Joueur
  section Partage avec l'adversaire
    Générer un lien de partage           : 5 : Joueur
    Copier le lien / QR code             : 5 : Joueur
    Envoyer le lien à l'adversaire       : 5 : Joueur
  section Export
    Exporter le warband en PDF           : 4 : Joueur
    Imprimer pour le tournoi             : 4 : Joueur
```

### Adversaire — Consulter un warband partagé

```mermaid
journey
  title Adversaire — Consulter un warband reçu et préparer sa contre-liste
  section Réception du lien
    Recevoir le lien de partage          : 4 : Adversaire
    Ouvrir le warband dans le navigateur : 5 : Adversaire
    Lire la liste des combattants adverses : 5 : Adversaire
  section Analyse du warband adverse
    Identifier les combattants menaçants : 4 : Adversaire
    Sélectionner un combattant cible     : 5 : Adversaire
    Lancer la simulation de confrontation : 5 : Adversaire
    Lire le graphe comparatif            : 4 : Adversaire
  section Préparation de la contre-liste
    Cliquer sur "Préparer mon warband"   : 4 : Adversaire
    Créer son propre compte              : 3 : Adversaire
    Construire son warband en réponse    : 4 : Adversaire
```

---

## Identité visuelle

| Élément | Valeur |
|---------|--------|
| Nom | **ForgeRoster** |
| Slogan | *"Build your warband. Crush your enemy."* |
| Fond principal | `#121110` noir chaud (dominant) |
| Panneaux | `#1B1A18`, surélevé `#24221F` |
| Bordures | `#2E2B27`, `#4A4640` sur les champs |
| Action | `#B01E23` rouge sang : boutons principaux, éléments actifs |
| Laiton | `#C9A24A` : Ducats, catégorie Chef, résultat critique |
| États | vert-de-gris `#6F8F7A` validé, ambre `#D08A2E` attention, rouge `#EB5A5F` erreur |
| Cartes de combattant | parchemin `#C8B892`, encre `#2A2420` |
| Texte | `#F2EEE6` principal, `#A39E95` secondaire |
| Typo titres | Cinzel (serif, ambiance affiche de propagande grimdark) |
| Typo UI | Inter |
| Typo chiffres | Roboto Mono |

Les valeurs sont définies une seule fois, en variables CSS dans [`frontend/src/styles/_tokens.scss`](frontend/src/styles/_tokens.scss), avec les mêmes noms que les variables Figma.

---

## Roadmap de développement

Un sprint dure une semaine. Le MVP est atteint à la fin du sprint 3. Détail dans le [planning](docs/02-gestion-projet/planning.md).

```
S0 — Cadrage et conception
├── Backlog, cas d'utilisation, MCD/MLD/MPD
└── Environnement Docker, architecture

S1 — Socle et authentification
├── Inscription et connexion (JWT + Bcrypt)
└── Base de données migrée et peuplée, CI

S2 — Warband Builder
├── Catalogue de la première faction
└── Composition du warband, budget en Ducats, sauvegarde

S3 — Calculateur (MVP)
├── Probabilités de réussite en temps réel
└── Équipement, règles spéciales, jet de blessure

S4 — Partage
├── Lien unique + QR code
└── Vue adversaire en lecture seule avec simulation

S5 — Export et gestion des warbands
├── Export PDF, recherche et duplication
├── Glisser-déposer des combattants
├── Gestion du catalogue par l'administrateur
└── Factions supplémentaires, responsive

S6 — Qualité, sécurité, déploiement
├── Application déployée, plan de tests exécuté
└── Dossier de projet et diaporama
```

---

## Modèle économique

| Plan | Prix | Fonctionnalités |
|------|------|-----------------|
| **Gratuit** | 0 €/mois | 5 warbands · Calculs basiques · Partage limité |
| **Pro** | 4,99 €/mois | Warbands illimités · Toutes factions · Export PDF |
| **Tournois** | 9,99 €/mois | Tout Pro + Stats avancées · Mode ligue · API |

---

## Risques & mitigation

| Risque | Mitigation |
|--------|------------|
| Jeu jeune, règles encore en évolution (v1.x) | Règles diffusées librement et gratuitement par l'éditeur (pas de risque de droits) ; versionner le catalogue de combattants pour suivre les mises à jour officielles |
| Complexité du système de pool de dés | Moteur de calcul isolé et testé unitairement (cf. [plan de tests](docs/05-tests/plan-tests.md)), focus sur une seule édition de règles en MVP |
| Adoption initiale faible | Marketing Reddit/Discord communauté Trench Crusade |
| Concurrence (Trench Companion et autres outils de list-building) | Différenciation : calculateur de probabilités intégré + partage en un lien, absents des outils existants |

