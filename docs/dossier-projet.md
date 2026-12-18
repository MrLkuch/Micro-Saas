# Dossier de projet — ForgeRoster

Titre professionnel Concepteur Développeur d'Applications

Brouillon du 14 décembre 2026

## Introduction

### Présentation du candidat

*\[À compléter : nom, parcours avant la formation, organisme et dates de formation, ce qui m'a amené au développement.\]*

### Résumé du projet

ForgeRoster est une application web destinée aux joueurs de Trench Crusade, un jeu de figurines. Elle permet de construire une bande de guerre, appelée warband, de calculer ses chances de réussite aux jets de dés et de partager sa liste avec un adversaire.

Le projet part d'un constat : ces trois opérations se font aujourd'hui à la main, sur papier ou sur tableur. Ce dossier présente la démarche suivie, de l'expression du besoin jusqu'à la préparation du déploiement.

*\[À compléter : une ou deux phrases sur l'état d'avancement réel au moment du dépôt du dossier.\]*

### Compétences couvertes par le projet

Le référentiel du titre regroupe onze compétences en trois activités. *\[À valider : retirer celles que le projet ne couvre pas au moment du dépôt.\]*

**Développer une application sécurisée**

- Installer et configurer son environnement de travail en fonction du projet
- Développer des interfaces utilisateur
- Développer des composants métier
- Contribuer à la gestion d'un projet informatique

**Concevoir et développer une application sécurisée organisée en couches**

- Analyser les besoins et maquetter une application
- Définir l'architecture logicielle d'une application
- Concevoir et mettre en place une base de données relationnelle
- Développer des composants d'accès aux données SQL et NoSQL

**Préparer le déploiement d'une application sécurisée**

- Préparer et exécuter les plans de tests d'une application
- Préparer et documenter le déploiement d'une application
- Contribuer à la mise en production dans une démarche DevOps

## Présentation et gestion du projet

### Présentation du projet

ForgeRoster est un projet de type micro-SaaS réalisé dans le cadre de la formation. Il s'adresse à la communauté des joueurs de Trench Crusade, un jeu de figurines dont les règles sont diffusées gratuitement par ses créateurs.

Le projet visait d'abord Warhammer 40 000. J'ai choisi de le recentrer sur Trench Crusade, un jeu de taille plus modeste, pour garder un périmètre réaliste.

*\[À compléter : origine de l'idée (pratique personnelle du jeu, demande d'un club, sujet libre de la formation), et qui a joué le rôle de porteur de projet ou de client.\]*

### Planning

*\[À compléter : dates de début et de fin, nombre de jours de travail effectifs, rythme (temps plein, en parallèle des cours).\]*

Le développement est découpé en sept sprints d'une semaine, détaillés dans le dépôt (docs/02-gestion-projet/planning.md).

| Sprint | Objectif | Points |
| --- | --- | --- |
| S0 | Cadrage et conception | 27 |
| S1 | Socle et authentification | 24 |
| S2 | Warband Builder | 27 |
| S3 | Calculateur, fin du MVP | 32 |
| S4 | Partage | 18 |
| S5 | Export et gestion des warbands | 34 |
| S6 | Qualité, sécurité, déploiement | 34 |

Le MVP est atteint à la fin du sprint 3 : un joueur crée un compte, construit et équipe un warband, puis lit ses probabilités de réussite. Le partage vient juste après, car il réutilise le warband et le calculateur.

### Équipe

J'ai mené le projet seul, avec l'aide d'une intelligence artificielle.

*\[À compléter : rôle du formateur.\]*

### Gestion de projet

J'ai suivi une démarche Scrum adaptée à un développeur seul : des sprints d'une semaine, un backlog priorisé et un tableau de suivi. Le tableau est sur GitHub Projects : chaque ticket est une issue du dépôt, avec son epic, son sprint, sa priorité et son estimation en points.

*\[À compléter : rituels réellement pratiqués, comme la revue de fin de sprint.\]*

Le backlog est rédigé sous forme de User Stories, selon le format demandé par la formation : « En tant que \[acteur\], je souhaite \[action\], afin de \[valeur apportée\] ». Chaque story porte ses critères d'acceptation et une priorité.

Le backlog compte 9 epics, 26 User Stories et 130 critères d'acceptation, répartis dans 58 tickets. Les tâches techniques, comme la configuration de l'intégration continue, sont des tickets séparés des User Stories.

Les tickets sont priorisés avec la méthode MoSCoW : 39 Must, 15 Should, 2 Could et 2 Won't. Must signifie indispensable au MVP ou au titre professionnel.

Exemple de User Story, FR-203 (Must, sprint 2, 5 points) :

> En tant que joueur, je souhaite ajouter ou retirer un combattant depuis une fenêtre de recherche afin de composer mon warband.

Deux de ses sept critères d'acceptation :

- Étant donné un warband ouvert, quand un combattant est ajouté depuis la fenêtre de recherche, alors il apparaît dans le warband et son coût est déduit du solde.
- Étant donné un combattant dont la limite de recrutement est atteinte, quand un exemplaire de plus est ajouté, alors l'ajout est bloqué et un message l'explique.

*\[À insérer : capture du tableau de suivi GitHub Projects.\]*

### Versionnage et workflow Git

Le code est versionné avec Git et hébergé sur GitHub.

*\[À compléter : stratégie de branches, convention de nommage des branches et des commits, usage des pull requests, protections éventuelles sur la branche principale.\]*

### Outils de travail

*\[À compléter : système d'exploitation, éditeur de code, outil de maquettage, outil de modélisation UML et Merise, outil de suivi de projet, assistants éventuels.\]*

## Expression des besoins

### Contexte

Avant chaque partie de Trench Crusade, un joueur compose son warband. Il recrute des combattants et de l'équipement dans la limite d'un budget exprimé en Ducats.

Pendant la partie, chaque action se résout par un jet de dés. Le joueur lance plusieurs dés à six faces et en retient deux, les meilleurs ou les moins bons selon les bonus et malus. Leur somme donne un échec, un succès (7 ou plus) ou un succès critique (12 ou plus).

*\[À vérifier dans le livre de règles officiel : seuils exacts, nombre de dés, nom et notation des caractéristiques d'un combattant.\]*

### Problématique

Comment permettre à un joueur de construire rapidement un warband valide, d'anticiper ses chances de réussite aux jets et de partager sa liste avec un adversaire, sans dépendre du papier ou d'un tableur ?

Trois difficultés reviennent.

- **La construction manuelle.** Les listes se font sur papier ou sur tableur, sans vérification automatique du budget.
- **Le calcul des probabilités.** Estimer ses chances sur un jet où l'on retient deux dés parmi plusieurs ne se fait pas de tête de façon fiable.
- **Le partage.** Les listes s'échangent par capture d'écran ou fichier texte, sans format commun.

Le temps perdu est estimé à environ 30 minutes par session de jeu. Cette estimation vient de mon expérience : des parties de Warhammer jouées avec un ami débutant et des parties filmées sur YouTube, où la majeure partie du temps passe dans les calculs. Le constat vaut pour Trench Crusade, qui repose lui aussi sur des jets de dés.

### Public visé

- **Le joueur régulier**, qui veut gagner du temps sur la construction de sa liste et sur les calculs en partie.
- **Le joueur de tournoi ou de campagne**, qui a besoin d'une liste vérifiée et imprimable.
- **Le club ou l'association**, qui cherche un format commun pour échanger les listes entre membres.

### Fonctionnalité principale

La fonctionnalité principale réunit la construction du warband et le calculateur de probabilités en temps réel. C'est elle qui répond directement à la problématique.

Le joueur choisit une faction, recrute des combattants depuis un catalogue et voit son budget en Ducats se mettre à jour. Il peut équiper chaque combattant et associer des règles spéciales à son warband.

L'équipement et les règles spéciales modifient les caractéristiques des combattants. Le calculateur en tient compte et affiche, pour une action donnée, la probabilité de succès, de succès critique et d'échec.

### Fonctionnalités secondaires

| Fonctionnalité | Ce qu'elle apporte |
| --- | --- |
| Création de compte et connexion | Retrouver ses warbands d'une session à l'autre |
| Partage par lien unique et QR code, durée réglable | Remplacer la capture d'écran |
| Vue adversaire en lecture seule, avec simulation | Préparer la partie avant de jouer |
| Export PDF | Disposer d'une liste imprimable en tournoi |
| Liste des warbands sauvegardés | Rouvrir, dupliquer ou supprimer une liste |

### Limites du projet

Le projet couvre une seule édition des règles de Trench Crusade. Il ne contient pas de moteur de règles complet : phases de jeu, scénarios et campagne restent hors périmètre.

Les règles spéciales s'appliquent au warband entier. Des règles et des caractéristiques propres à un combattant sont prévues dans un second temps, et le modèle de données est conçu pour les accueillir.

L'application est un site web adapté aux petits écrans, sans application mobile native.

*\[À valider : exigences chiffrées du cahier des charges, en particulier l'affichage du calcul en moins de 200 ms.\]*

## Conception fonctionnelle

### Acteurs

Trois acteurs utilisent l'application.

- **Le joueur** crée, gère et partage ses warbands. C'est l'acteur principal.
- **L'adversaire** consulte un warband reçu par lien et lance des simulations. Il n'a pas besoin de compte.
- **L'administrateur** gère le catalogue : factions, combattants, équipements et règles spéciales.

Un compte a un seul rôle. L'administrateur ne construit pas de warband : il agit uniquement sur le catalogue. Pour jouer, il crée un second compte.

### Cas d'utilisation

Le diagramme de cas d'utilisation répond à une question simple : qui peut faire quoi dans l'application. Il reste au niveau des fonctionnalités métier, sans décrire les écrans.

![Diagramme de cas d'utilisation](03-conception/uml/cas-utilisation.svg)

Le diagramme compte onze cas d'utilisation.

1. Créer un compte et se connecter.
2. Construire un warband, ce qui inclut l'ajout et le retrait de combattants.
3. Équiper un combattant, en extension de la construction.
4. Associer des règles spéciales au warband, en extension de la construction.
5. Calculer les probabilités de réussite.
6. Partager un warband par lien.
7. Exporter un warband en PDF.
8. Gérer ses warbands sauvegardés.
9. Consulter un warband partagé, côté adversaire.
10. Simuler une confrontation, côté adversaire, en extension de la consultation.
11. Gérer le catalogue, côté administrateur.

### Charte graphique

La direction artistique reprend l'ambiance de Trench Crusade : un fond sombre et chaud, le rouge pour les actions principales, le laiton pour les Ducats et le parchemin pour les cartes de combattant. Chaque couleur a un rôle : un état n'est jamais signalé par la couleur seule, il a aussi une icône et un texte.

| Élément | Valeur |
| --- | --- |
| Fond principal | Noir chaud `#121110` |
| Panneaux | `#1B1A18`, surélevé `#24221F` |
| Bordures | `#2E2B27` et `#4A4640` sur les champs |
| Action | Rouge `#B01E23` |
| Ducats, catégorie Chef, résultat critique | Laiton `#C9A24A` |
| États | Vert-de-gris `#6F8F7A` validé, ambre `#D08A2E` attention, rouge `#EB5A5F` erreur |
| Cartes de combattant | Parchemin `#C8B892`, encre `#2A2420` |
| Texte | Blanc cassé `#F2EEE6`, gris `#A39E95` pour le texte secondaire |
| Typographie des titres | Cinzel |
| Typographie de l'interface | Inter |
| Typographie des chiffres | Roboto Mono |

Les couleurs, espacements et arrondis sont des variables Figma, reprises à l'identique en variables CSS dans le frontend. Le thème PrimeNG est recoloré à partir de ces valeurs. Les polices sont hébergées avec l'application, sans appel à un service externe.

*\[À compléter : logo, vérification des contrastes au regard du RGAA.\]*

### Wireframes et maquettes

La conception de l'interface s'est faite en deux temps. Les wireframes posent d'abord la position des éléments, sans couleur ni style. Les maquettes appliquent ensuite la charte graphique sur la même structure.

J'ai choisi d'ouvrir plusieurs écrans en fenêtre modale plutôt qu'en page séparée. \[À compléter : la raison de ce choix, avec mes mots.\]

| Écran | Forme | Contenu |
| --- | --- | --- |
| Construction du warband | Page | Trois colonnes : factions et catalogue, warband, calculateur |
| Ajout d'un combattant | Fenêtre modale | Recherche, filtres, profil et aperçu des probabilités |
| Équipement d'un combattant | Fenêtre modale | Emplacements d'équipement et effet sur le profil |
| Partage | Fenêtre modale | Lien unique, QR code, durée de validité |
| Export PDF | Fenêtre modale | Aperçu et choix du contenu à inclure |
| Vue adversaire | Page | Warband en lecture seule et simulation |
| Mes warbands | Page | Liste avec recherche, filtres et actions |

*\[À insérer : un wireframe et la maquette correspondante pour un ou deux écrans ; le reste en annexe. Les fichiers sont dans docs/03-conception/maquettes.\]*

*\[À compléter : schéma d'enchaînement des écrans, demandé par le référentiel, et version mobile si elle est maquettée.\]*

## Modélisation des données

La base de données est modélisée selon la méthode Merise, en trois étapes : conceptuelle, logique puis physique.

### MCD — Modèle Conceptuel de Données

Le MCD décrit les entités du domaine et leurs associations, sans détail technique.

Les noms du modèle sont en anglais, comme le code.

| Entité | Nom dans le modèle | Rôle |
| --- | --- | --- |
| Utilisateur | ACCOUNT | Compte d'un joueur ou d'un administrateur |
| Faction | FACTION | Faction du jeu, Fidèle ou Déchue |
| Combattant | WARRIOR | Profil de référence d'un combattant, identique dans toutes les listes |
| Capacité | WARRIOR_ABILITY | Capacité propre à un combattant |
| Mot-clé | KEYWORD | Mot-clé du jeu porté par un combattant ou un équipement (ELITE, HEAVY…) |
| Équipement | EQUIPMENT | Arme, protection, matériel ou option, avec son profil et ses conditions de port |
| Règle spéciale | SPECIAL_RULE | Bonus ou malus applicable à un warband, réservé ou non à une faction |
| Liste de bande | WARBAND_LIST | Liste de base d'une faction ou une de ses variantes, avec son budget de départ |
| Règle de liste | LIST_RULE | Règle propre à une liste, appliquée d'office |
| Combattant de liste | LIST_WARRIOR | Combattant recrutable dans une liste, avec son coût, sa monnaie et sa disponibilité |
| Capacité de liste | LIST_WARRIOR_ABILITY | Capacité ajoutée, remplacée ou retirée pour un combattant d'une liste |
| Équipement de liste | LIST_EQUIPMENT | Équipement de l'armurerie d'une liste, avec son coût, sa monnaie et sa limite |
| Warband | WARBAND | Bande de guerre créée par un joueur, avec un budget en Ducats et en Glory Points |
| Recrue | RECRUIT | Combattant d'une liste placé dans un warband, avec sa quantité |
| Partage | SHARE_LINK | Lien de partage, avec son jeton et sa date d'expiration |

Les vingt-trois associations retenues sont les suivantes.

- Un utilisateur crée plusieurs warbands ; un warband a un seul créateur (CREATES).
- Une faction propose plusieurs combattants ; un combattant appartient à une seule faction (OFFERS).
- Un combattant porte plusieurs mots-clés (HAS_KEYWORD) et plusieurs capacités (HAS_ABILITY).
- Un équipement donne plusieurs mots-clés (GRANTS) et peut en exiger un autre (REQUIRES).
- Une faction publie une liste de base et ses variantes (PUBLISHES) ; une variante est tirée d'une liste de base (VARIANT OF).
- Une liste a ses propres règles (DEFINES), ses combattants (ENLISTS) et son armurerie (STOCKS). Chaque entrée correspond à un combattant (IS) ou à un équipement (SUPPLIES) du catalogue.
- Une liste peut ajouter, remplacer ou retirer une capacité d'un combattant (MODIFIES, REPLACES).
- Un combattant d'une liste peut prendre, doit acheter ou possède d'office des équipements de l'armurerie (ENTITLES).
- Un warband suit une seule liste (FOLLOWS).
- Un warband regroupe plusieurs recrues (CONTAINS), chacune issue d'un combattant de sa liste (INSTANTIATES).
- Une recrue porte plusieurs équipements de l'armurerie, en un ou plusieurs exemplaires (CARRIES).
- Un warband applique plusieurs règles spéciales, et une règle peut s'appliquer à plusieurs warbands (APPLIES).
- Un warband génère plusieurs liens de partage ; un lien concerne un seul warband (GENERATES).
- Une règle spéciale est réservée à une faction au plus ; sans lien, elle vaut pour toutes (RESERVED FOR).

Le catalogue général et les listes de bande sont séparés. Le combattant et l'équipement décrivent un profil, identique partout ; la liste dit ce qu'elle en fait : prix, monnaie, disponibilité, limite. Le même Machine Gun coûte 2 Glory Points dans la liste de base des Trench Pilgrims et 40 Ducats dans une de ses variantes.

La règle spéciale est une entité à part entière, indépendante du warband. Si des règles propres à un combattant sont ajoutées plus tard, il suffira d'une nouvelle association vers la même entité, sans toucher à l'existant.

![Modèle Conceptuel de Données](03-conception/mcd/mcd.svg)

Le détail des attributs, des cardinalités et des choix de modélisation se trouve dans le dépôt (docs/03-conception/mcd/mcd.md).

### MLD — Modèle Logique de Données

Le MLD transforme les entités en tables. Les clés primaires et étrangères apparaissent, et chaque association de plusieurs à plusieurs devient une table de jointure.

*\[À insérer : schéma du MLD.\]*

### MPD — Modèle Physique de Données

Le MPD précise les types de colonnes, les contraintes et les index pour PostgreSQL, le système de gestion de base de données retenu.

*\[À insérer : schéma du MPD et extrait du script de création de la base.\]*

*\[À compléter : principaux choix de modélisation à défendre (types d'identifiants, valeurs calculées ou stockées, règles de nommage, droits d'accès des utilisateurs de la base, jeu de données de test et sa sauvegarde).\]*

## Spécifications techniques

### Architecture

L'application est organisée en trois couches. Chacune a une responsabilité précise et ne communique qu'avec sa voisine.

La couche de présentation s'exécute dans le navigateur. Elle affiche les données et transmet les actions de l'utilisateur. La couche métier reçoit ces demandes, vérifie les droits et la validité des données, puis interroge la base. La couche de données assure le stockage.

Le navigateur n'accède jamais directement à la base. Toute lecture ou écriture passe par l'API, qui applique les contrôles.

```mermaid
flowchart LR
    P["Présentation<br/>Navigateur<br/>Angular et PrimeNG"]
    M["Métier<br/>API REST, Node.js et Express<br/>Contrôle des droits, validation"]
    D["Données<br/>PostgreSQL<br/>Accès par Prisma"]
    P <-->|HTTPS, JSON, jeton JWT| M
    M <-->|requêtes SQL| D
```

Le dépôt réunit trois parties gérées avec les workspaces npm : frontend, backend et shared. Le dossier shared contient les types et les règles métier communes. Le calcul de probabilités s'exécute ainsi dans le navigateur, et les règles d'un warband sont vérifiées avec le même code à l'écran et sur l'API.

Le frontend est rangé par fonctionnalité : authentification, construction du warband, calculateur, mes warbands, partage, export et administration. Chaque fonctionnalité a ses pages, ses composants, un service pour les appels à l'API et un store en Signals.

Le backend est découpé en modules, un par domaine. Chaque module suit trois couches. La route associe une URL à son contrôleur. Le contrôleur traduit la requête HTTP, sans règle métier. Le service applique les règles métier et accède aux données avec Prisma. Les schémas Zod valident les entrées avant le contrôleur.

L'interface prévient, l'API décide : tout contrôle fait dans le navigateur est refait côté serveur. Le propriétaire d'un warband, le rôle administrateur et la validité d'un lien ne sont vérifiés que par l'API.

Le détail, avec la circulation des données pour trois parcours, se trouve dans le dépôt (docs/03-conception/architecture.md).

### Choix technologiques

J'ai retenu Angular et Node.js parce que ce sont les technologies sur lesquelles je suis à l'aise. Le projet initial prévoyait React, que j'ai écarté.

| Domaine | Choix | État |
| --- | --- | --- |
| Langage | TypeScript 6, côté client et côté serveur | Retenu |
| Frontend | Angular 22 | Retenu |
| Composants d'interface | PrimeNG 22 | Retenu |
| Backend | Node.js 24 et Express 5, API REST | Retenu |
| Authentification | JWT, mots de passe hachés avec bcrypt | Retenu |
| Base de données | PostgreSQL 18 | Retenu |
| Accès aux données | Prisma 7 | Retenu |
| Environnement de développement | Docker et Docker Compose | Demandé par la formation, en place |
| Intégration continue | GitHub Actions | Retenu |
| Hébergement | Vercel pour le frontend, Railway pour l'API et la base | Retenu, à confirmer |
| Gestion d'état côté client | Signals d'Angular | Retenu |
| Validation des entrées | Zod 4 | Retenu |
| Tests | Vitest 5, Supertest pour l'API | Retenu |
| Génération du PDF | pdfmake | Retenu |
| Génération du QR code | qrcode | Retenu |

Les versions ont été vérifiées le 2 novembre 2026 et installées à l'initialisation du projet.

### Couche présentation

Angular impose une structure en composants et en services, ce qui facilite la séparation des responsabilités. PrimeNG remplace Tailwind CSS, prévu au départ : la bibliothèque fournit les fenêtres modales, tableaux et listes déroulantes dont les maquettes ont besoin.

*\[À compléter : justification personnelle de PrimeNG et de la gestion d'état, une fois les choix confirmés.\]*

### Couche métier

L'API REST est développée avec Express sur Node.js. Elle gère l'authentification, le contrôle d'accès et l'enregistrement des warbands.

*\[À compléter : liste des principales routes, format des échanges, gestion des erreurs.\]*

### Couche données

Les données du projet sont fortement liées entre elles : un warband contient des combattants, qui portent des équipements. Une base relationnelle s'impose, et j'ai retenu PostgreSQL. Prisma fait le lien entre le code TypeScript et la base.

*\[À compléter : usage éventuel d'une base NoSQL. Le référentiel cite les composants d'accès aux données « SQL et NoSQL », et le projet ne prévoit rien de ce côté pour l'instant.\]*

### Éco-conception

*\[À compléter : besoins d'éco-conception identifiés et mesures prises. Le référentiel le demande dans la définition de l'architecture.\]*

## Réalisations

Cette partie présentera les extraits de code les plus significatifs, avec les raisons de chaque choix. Les projets frontend, backend et shared sont initialisés, mais le développement des fonctionnalités n'a pas commencé à la date de ce brouillon.

Le référentiel attend quatre types d'extraits.

### Interfaces utilisateur

*\[À compléter : captures d'écran d'une ou deux interfaces et code correspondant. Écran pressenti : la construction du warband.\]*

### Composants métier

*\[À compléter : extrait d'un composant métier. Candidat naturel : le calcul de probabilités, qui est la fonctionnalité principale.\]*

### Composants d'accès aux données

*\[À compléter : extrait d'un accès aux données, par exemple l'enregistrement d'un warband avec ses combattants et leur équipement.\]*

### Autres composants

*\[À compléter : contrôleur, middleware d'authentification ou utilitaire.\]*

### Diagramme de séquence

Le cas le plus significatif est le calcul des probabilités de réussite, cœur de l'application. Le warband est lu une fois depuis l'API, qui contrôle le jeton, valide la requête et vérifie que le warband appartient au joueur. Le calcul se fait ensuite entièrement dans le navigateur : à chaque changement, le store réunit le profil, l'équipement et les règles spéciales, et le moteur de `shared` renvoie les probabilités sans appel au serveur. C'est ce qui permet de répondre en moins de 200 ms.

![](03-conception/uml/sequence-calcul.svg)

## Sécurité

Les mesures ci-dessous sont celles prévues dans le cahier des charges. Elles ne sont pas encore mises en œuvre.

- **Mots de passe** : hachés avec bcrypt avant stockage, jamais conservés en clair.
- **Authentification** : jeton JWT à durée de vie limitée.
- **Contrôle d'accès** : un joueur n'accède qu'à ses propres warbands.
- **Validation** : toutes les données reçues par l'API sont contrôlées avant traitement.
- **Partage** : un lien expiré n'affiche plus rien, et la vue adversaire est en lecture seule.
- **Données personnelles** : seuls l'adresse e-mail et le pseudo sont collectés.

*\[À compléter une fois le code écrit : mode de transport et de stockage du jeton côté client, protection contre les injections SQL, les failles XSS et CSRF, mentions légales RGPD, extraits de code à l'appui.\]*

## Plan de tests

*\[À compléter : stratégie de tests (statiques, unitaires, d'intégration, de bout en bout), outils retenus, environnement de test, exemples de tests réellement écrits.\]*

## Jeu d'essai

Le jeu d'essai portera sur la fonctionnalité la plus représentative : le calcul de probabilités. Le référentiel demande les données en entrée, les données attendues, les données obtenues et l'analyse des écarts.

| Cas testé | Données en entrée | Résultat attendu | Résultat obtenu | Écart |
| --- | --- | --- | --- | --- |
| *\[À compléter\]* |  |  |  |  |

*\[À prévoir : cas nominaux, cas limites et cas d'usage malveillant.\]*

## Déploiement et démarche CI/CD

### Environnement de développement

L'environnement de développement repose sur Docker et Docker Compose. Il doit se lancer en une commande et se reproduire à l'identique sur une autre machine.

| Service | Rôle | Port |
| --- | --- | --- |
| frontend | Sert l'application Angular et la recharge à chaque modification | 4200 |
| api | Exécute l'API Express et la redémarre à chaque modification | 3000 |
| db | Base de données PostgreSQL 18 | 5432 |
| adminer | Consultation de la base depuis le navigateur | 8080 |

Les services partagent un réseau où chacun est joignable par son nom : l'API contacte la base à l'adresse db, et non localhost. L'API et Adminer attendent que la base réponde à son contrôle de santé avant de démarrer.

Un volume nommé conserve les données de la base quand les conteneurs sont arrêtés. Le code source du poste est monté dans les conteneurs, pour que les modifications soient prises en compte sans reconstruire l'image. Au premier démarrage, le script de création de la base crée les tables.

Les identifiants de la base sont lus dans un fichier .env, hors du dépôt. Seul .env.example, sans valeur sensible, est partagé.

L'environnement a été testé le 13 décembre 2026 : les quatre services démarrent, la base contient les onze tables, et les données sont conservées après un arrêt complet.

*\[À insérer : extrait du fichier docker-compose.yml.\]*

### Intégration continue

L'intégration continue est prévue avec GitHub Actions.

*\[À compléter : déclencheurs, étapes du pipeline (analyse du code, tests, construction), outil de contrôle de la qualité du code, schéma de la chaîne.\]*

### Déploiement

L'hébergement prévu sépare le frontend, sur Vercel, de l'API et de la base de données, sur Railway.

*\[À confirmer : cohérence entre cet hébergement et l'environnement Docker demandé par la formation.\]*

*\[À compléter : procédure de déploiement, environnements, gestion des secrets, adresse de l'application en ligne.\]*

## Veille sur la sécurité

*\[À compléter : sources suivies pendant le projet, vulnérabilités étudiées, failles éventuellement trouvées dans l'application et corrections apportées. Le référentiel demande une veille réellement menée.\]*

## Perspectives d'évolution

Plusieurs évolutions sont déjà identifiées et laissées hors du périmètre actuel.

- **Règles et caractéristiques propres à un combattant.** Le modèle de données est prévu pour les accueillir sans refonte.
- **Factions supplémentaires**, au-delà de la première faction du MVP.
- **Offres payantes.** Le projet d'origine envisage un modèle freemium à trois niveaux.

*\[À compléter en fin de projet : ce qui n'a pas pu être réalisé, les améliorations de sécurité et de performance envisagées.\]*

## Conclusion

*\[À compléter : bilan personnel, difficultés rencontrées, satisfactions, ce que le projet m'a appris.\]*

## Remerciements

*\[À compléter.\]*

## Annexes

Les annexes sont limitées à 40 pages. Elles portent sur la fonctionnalité la plus représentative du projet.

*\[À insérer, selon ce qui existera au moment du dépôt :\]*

- A1 — Diagramme de cas d'utilisation
- A2 — MCD
- A3 — MLD
- A4 — MPD
- B1 — Charte graphique
- B2 — Wireframes
- B3 — Maquettes
- C1 — Diagramme de séquence
- C2 — Code des composants métier les plus significatifs
- C3 — Code des composants d'accès aux données
- D1 — Schéma de la chaîne CI/CD
- E1 — Code du jeu d'essai

## Éléments manquants ou à préciser

Liste de travail, à supprimer avant impression. Chaque point correspond à un repère entre crochets dans le dossier.

### Informations que je suis seul à connaître

- [ ] Présentation du candidat : nom, parcours, organisme et dates de formation
- [ ] Origine de l'idée et rôle du formateur (porteur de projet, client fictif)
- [x] Projet mené seul ou en équipe
- [ ] Dates de début et de fin, nombre de jours de travail, date du jury
- [x] Méthode de gestion de projet réellement pratiquée et outil de suivi
- [ ] Stratégie de branches et conventions Git
- [ ] Outils de travail, y compris l'usage éventuel d'assistants IA et la façon de le présenter
- [ ] Raison du choix des fenêtres modales
- [x] Source de l'estimation « 30 minutes perdues par session »
- [ ] Conclusion et remerciements

### Décisions à prendre

- [x] Nom de la page des warbands sauvegardés
- [x] Rôle administrateur pour gérer le catalogue : retenu le 9 octobre
- [x] Typographies : Cinzel et Inter, à revoir si le rendu ne convient pas
- [ ] Codes couleur définitifs et logo
- [x] Gestion d'état, validation, tests, PDF, QR code : confirmer ou remplacer les outils proposés
- [x] Versions exactes des technologies
- [ ] Hébergement : Vercel et Railway, ou déploiement par conteneurs
- [x] Journal de calcul : retiré du MVP le 9 octobre
- [ ] Usage d'une base NoSQL, citée dans le référentiel
- [x] Planning en sept sprints validé ; les dates restent à caler
- [ ] Exigences chiffrées, dont le calcul en moins de 200 ms

### Points à vérifier

- [ ] Règles de Trench Crusade dans le livre officiel : seuils de réussite, nombre de dés, caractéristiques d'un combattant, noms des factions, budget en Ducats
- [ ] Conditions d'utilisation des règles et des noms du jeu dans une application tierce
- [ ] Existence d'outils concurrents et ce qu'ils proposent

### Livrables à produire

- [x] Backlog : User Stories, critères d'acceptation, priorisation
- [ ] Capture du tableau de suivi
- [x] Diagramme de cas d'utilisation
- [x] MCD, MLD, MPD et script de création de la base
- [ ] Schéma d'enchaînement des écrans
- [x] Diagramme de séquence du cas le plus significatif
- [x] Organisation détaillée du frontend et du backend
- [x] Environnement Docker Compose
- [ ] Besoins d'éco-conception

### À rédiger après le développement

- [ ] Réalisations : captures d'écran et extraits de code commentés
- [ ] Sécurité : mesures réellement mises en place, avec le code
- [ ] Plan de tests et jeu d'essai
- [ ] Chaîne CI/CD et procédure de déploiement
- [ ] Veille sur la sécurité
- [ ] Accessibilité (RGAA) et mentions légales (RGPD)
- [ ] Annexes

### Rappel du référentiel

Le dossier fait entre 40 et 60 pages hors page de garde, sommaire et annexes. Les annexes font 40 pages au maximum.
