# MPD — Modèle Physique de Données

Dernière étape de la méthode Merise. Le MPD traduit le [MLD](mld.md) pour un système de gestion de base de données précis, ici PostgreSQL : chaque colonne reçoit un type, et les règles du domaine deviennent des contraintes.

Le script de création est dans [mpd.sql](mpd.sql).

## Diagramme

```mermaid
erDiagram
    account ||--o{ warband : ""
    faction ||--o{ warrior : ""
    faction |o--o{ special_rule : ""
    faction ||--o{ warband_list : ""
    warband_list |o--o{ warband_list : ""
    warrior ||--o{ warrior_keyword : ""
    keyword ||--o{ warrior_keyword : ""
    warrior ||--o{ warrior_ability : ""
    equipment ||--o{ equipment_keyword : ""
    keyword ||--o{ equipment_keyword : ""
    equipment |o--o{ equipment : ""
    warband_list ||--o{ list_rule : ""
    warband_list ||--o{ list_warrior : ""
    warrior ||--o{ list_warrior : ""
    list_warrior ||--o{ list_warrior_ability : ""
    warrior_ability |o--o{ list_warrior_ability : ""
    warband_list ||--o{ list_equipment : ""
    equipment ||--o{ list_equipment : ""
    list_warrior ||--o{ list_warrior_equipment : ""
    list_equipment ||--o{ list_warrior_equipment : ""
    warband_list ||--o{ warband : ""
    warband ||--o{ recruit : ""
    list_warrior ||--o{ recruit : ""
    recruit ||--o{ recruit_equipment : ""
    list_equipment ||--o{ recruit_equipment : ""
    warband ||--o{ warband_special_rule : ""
    special_rule ||--o{ warband_special_rule : ""
    warband ||--o{ share_link : ""

    account {
        uuid id PK
        varchar email UK
        varchar username UK
        varchar password_hash
        varchar role
        timestamptz created_at
    }
    faction {
        integer id PK
        varchar name UK
        text description
        varchar alignment
    }
    warrior {
        integer id PK
        varchar name
        text description
        smallint movement
        varchar movement_type
        smallint ranged
        smallint melee
        smallint armor
        smallint base_size
        integer faction_id FK
    }
    keyword {
        integer id PK
        varchar name UK
        text description
    }
    warrior_keyword {
        integer warrior_id PK, FK
        integer keyword_id PK, FK
        varchar value
    }
    warrior_ability {
        integer id PK
        varchar name
        text description
        integer warrior_id FK
    }
    equipment {
        integer id PK
        varchar name UK
        text description
        varchar category
        smallint hands
        varchar range
        smallint dice_mod
        smallint injury_dice_mod
        smallint injury_mod
        smallint ranged_mod
        smallint armor_mod
        boolean is_headgear
        boolean shield_combo
        boolean has_bayonet_lug
        boolean needs_bayonet_lug
        integer required_equipment_id FK
    }
    equipment_keyword {
        integer equipment_id PK, FK
        integer keyword_id PK, FK
        varchar value
    }
    special_rule {
        integer id PK
        varchar name UK
        text description
        smallint movement_mod
        smallint melee_mod
        smallint ranged_mod
        smallint armor_mod
        smallint injury_dice_mod
        smallint injury_mod
        integer faction_id FK
    }
    warband_list {
        integer id PK
        varchar name UK
        text description
        integer starting_ducats
        integer starting_glory
        integer faction_id FK
        integer base_list_id FK
    }
    list_rule {
        integer id PK
        varchar name
        text description
        integer warband_list_id FK
    }
    list_warrior {
        integer id PK
        integer cost
        varchar currency
        smallint min_count
        smallint max_count
        smallint ranged_override
        smallint melee_override
        smallint armor_override
        integer warband_list_id FK
        integer warrior_id FK
    }
    list_warrior_ability {
        integer id PK
        varchar name
        text description
        integer list_warrior_id FK
        integer replaced_ability_id FK
    }
    list_equipment {
        integer id PK
        integer cost
        varchar currency
        smallint max_per_warband
        integer warband_list_id FK
        integer equipment_id FK
    }
    list_warrior_equipment {
        integer list_warrior_id PK, FK
        integer list_equipment_id PK, FK
        varchar mode
        smallint max_per_warband
        integer cost_override
    }
    warband {
        uuid id PK
        varchar name
        integer ducat_budget
        integer glory_budget
        timestamptz created_at
        timestamptz updated_at
        uuid account_id FK
        integer warband_list_id FK
    }
    recruit {
        uuid id PK
        smallint quantity
        varchar nickname
        uuid warband_id FK
        integer list_warrior_id FK
    }
    recruit_equipment {
        uuid recruit_id PK, FK
        integer list_equipment_id PK, FK
        smallint quantity
    }
    warband_special_rule {
        uuid warband_id PK, FK
        integer special_rule_id PK, FK
    }
    share_link {
        integer id PK
        varchar token UK
        timestamptz created_at
        timestamptz expires_at
        boolean is_active
        uuid warband_id FK
    }
```

## Choix de types

| Donnée | Type | Raison |
|---|---|---|
| Identifiant d'un utilisateur, d'un warband, d'une recrue | `UUID` | Ces identifiants circulent dans les adresses et les requêtes. Un entier qui s'incrémente se devine : il suffirait de changer un chiffre pour viser le warband d'un autre joueur. Un UUID est imprévisible. |
| Identifiant du catalogue, des listes et d'un partage | `INTEGER` auto-généré | Données publiques ou jamais exposées. Le partage est désigné par son jeton, pas par son identifiant. |
| Dates | `TIMESTAMPTZ` | Conserve le fuseau horaire, nécessaire pour comparer une date d'expiration à l'heure courante. |
| Caractéristiques, modificateurs, disponibilités, limites, taille de socle | `SMALLINT` | Petites valeurs entières. Un modificateur peut être négatif. Une caractéristique vide signifie « - », une disponibilité ou une limite vide signifie illimitée. |
| Coûts et budgets | `INTEGER` | Les Ducats et les Glory Points sont des nombres entiers. |
| Rôle, camp, monnaie, catégorie d'équipement, mode d'accès | `VARCHAR` avec contrainte `CHECK` | Liste fermée de valeurs. Plus simple à faire évoluer qu'un type `ENUM`, qui demande une modification de structure pour ajouter une valeur. |
| Portée, paramètre d'un mot-clé | `VARCHAR` | Valeurs du livre de règles qui ne sont pas toujours un nombre : `12"/Melee`, `6"-36"`, `BLAST 3"`. |
| Conditions de port (coiffe, combo bouclier, tenon de baïonnette) | `BOOLEAN` | Vrai ou faux, sans autre valeur. |
| Description | `TEXT` | Longueur libre. |

## Contraintes

| Règle du domaine | Contrainte |
|---|---|
| Deux comptes ne partagent ni e-mail ni pseudo | `UNIQUE` sur `email` et sur `username` |
| Un rôle vaut PLAYER ou ADMIN | `CHECK` sur `role` |
| Une faction est Fidèle ou Déchue | `CHECK` sur `alignment` |
| Un mouvement n'est jamais négatif, un socle a une taille | `CHECK (movement >= 0)` et `CHECK (base_size > 0)` |
| Une catégorie d'équipement fait partie de la liste du livre de règles | `CHECK` sur `category` |
| Une arme se tient à une ou deux mains | `CHECK (hands IN (1, 2))` |
| Un équipement ne s'exige pas lui-même, une liste n'est pas sa propre variante | `CHECK (required_equipment_id <> id)` et `CHECK (base_list_id <> id)` |
| Une monnaie vaut DUCAT ou GLORY | `CHECK` sur `currency` |
| Un coût, un budget de départ ou un budget en Glory Points n'est jamais négatif | `CHECK (... >= 0)` |
| Un budget en Ducats est strictement positif | `CHECK (ducat_budget > 0)` |
| Une disponibilité minimale n'est jamais négative | `CHECK (min_count >= 0)` |
| Une disponibilité maximale vaut au moins 1 et au moins le minimum | `CHECK (max_count >= 1)` et `CHECK (max_count >= min_count)` |
| Une limite vaut au moins 1 | `CHECK (max_per_warband >= 1)` |
| Un mode d'accès vaut OPTIONAL, REQUIRED ou INNATE | `CHECK` sur `mode` |
| Une recrue ou un équipement porté compte au moins un exemplaire | `CHECK (quantity >= 1)` |
| Un lien expire après sa création | `CHECK (expires_at > created_at)` |
| Un jeton de partage est unique | `UNIQUE` sur `token` |
| Deux combattants d'une même faction n'ont pas le même nom | `UNIQUE (faction_id, name)` |
| Un combattant ou un équipement n'apparaît qu'une fois par liste | `UNIQUE (warband_list_id, warrior_id)` et `UNIQUE (warband_list_id, equipment_id)` |
| Un changement de capacité ajoute, remplace ou retire : il n'est jamais vide | `CHECK (name IS NOT NULL OR replaced_ability_id IS NOT NULL)` |
| Une capacité du profil n'est remplacée ou retirée qu'une fois par entrée de liste | `UNIQUE (list_warrior_id, replaced_ability_id)` |
| Un mot-clé n'est porté qu'une fois par combattant ou par équipement | Clés primaires composées de `warrior_keyword` et `equipment_keyword` |

## Comportement à la suppression

| Suppression de | Effet | Raison |
|---|---|---|
| Un utilisateur | Ses warbands, recrues, équipements portés, règles appliquées et partages sont supprimés (`CASCADE`) | Droit à l'effacement prévu par le RGPD : aucune donnée du joueur ne subsiste |
| Un warband | Ses recrues, règles appliquées et partages sont supprimés (`CASCADE`) | Ces données n'ont pas de sens sans le warband |
| Un combattant ou un équipement | Ses mots-clés et capacités sont supprimés (`CASCADE`), avec les changements de capacité qui les visent | Ils n'existent que pour lui |
| Une liste de bande | Ses règles, ses entrées et ses droits d'accès sont supprimés (`CASCADE`), sauf si un warband la suit | La liste se retire d'un bloc tant qu'aucun joueur ne l'utilise |
| Une faction, une liste, un combattant, un équipement, un mot-clé ou une règle encore utilisés | Refusée (`RESTRICT`) | Un administrateur ne peut pas casser les warbands des joueurs en retirant une donnée de référence |

## Index

PostgreSQL crée un index pour chaque clé primaire et chaque contrainte `UNIQUE`, mais pas pour les clés étrangères. Quinze index sont ajoutés sur les colonnes servant de filtre aux requêtes courantes.

| Index | Requête servie |
|---|---|
| `warband (account_id)` | Lister les warbands d'un joueur |
| `warband (warband_list_id)` | Vérifier qu'une liste est encore suivie avant de la supprimer |
| `recruit (warband_id)` | Charger les recrues d'un warband |
| `recruit (list_warrior_id)` | Vérifier qu'une entrée de liste est encore recrutée avant de la supprimer |
| `warrior (faction_id)` | Afficher les combattants d'une faction |
| `warrior_keyword (keyword_id)` | Retrouver les combattants qui portent un mot-clé (ELITE) |
| `equipment_keyword (keyword_id)` | Retrouver les équipements qui portent un mot-clé (HEAVY) |
| `warband_list (faction_id)` | Afficher les listes d'une faction |
| `list_warrior (warrior_id)` | Retrouver les listes qui proposent un combattant |
| `list_equipment (equipment_id)` | Retrouver les armureries qui proposent un équipement |
| `list_warrior_equipment (list_equipment_id)` | Retrouver les combattants qui ont accès à un équipement |
| `list_warrior_ability (replaced_ability_id)` | Retrouver les listes qui changent une capacité |
| `share_link (warband_id)` | Lister les liens d'un warband |
| `recruit_equipment (list_equipment_id)` | Vérifier qu'un équipement est encore porté avant de le supprimer |
| `special_rule (faction_id)` | Lister les règles proposées à une faction |

## Règles vérifiées par l'application

Ces règles ne sont pas garanties par la base et devront être contrôlées dans la couche métier, côté API. Elles se lisent à partir des colonnes du catalogue et des listes.

1. Une recrue est une entrée de la liste que suit son warband, et elle ne porte que des équipements de l'armurerie de cette liste auxquels elle a droit.
2. Les Ducats et les Glory Points dépensés ne dépassent pas les budgets du warband. Un équipement INNATE est gratuit, `cost_override` remplace le prix de l'armurerie.
3. Un warband respecte la disponibilité minimale et maximale de chaque entrée de liste. Il peut être sauvegardé incomplet, mais ni partagé ni exporté.
4. Un warband compte 6 combattants avec le mot-clé ELITE au plus.
5. Un warband respecte la limite de chaque équipement, pour toute la bande et par type de combattant.
6. Un combattant porte au plus deux armes de tir à une main ou une à deux mains, de même pour les armes de corps à corps, un type de grenade, une armure, un bouclier et une coiffe. Il ne porte pas deux fois le même matériel, ni plus d'une arme HEAVY.
7. Un bouclier ne va avec une arme à deux mains que si les deux ont `shield_combo`. Une baïonnette demande une arme de tir avec `has_bayonet_lug`, et un équipement avec `required_equipment_id` demande cet équipement.
8. Une capacité remplacée ou retirée appartient au combattant de l'entrée de liste.
9. Un équipement REQUIRED est acheté pour chaque combattant concerné, un équipement INNATE est toujours présent.
10. Une règle réservée à une faction ne s'applique qu'à un warband de cette faction.
11. Un warband n'a qu'un seul lien de partage actif : un nouveau lien désactive le précédent.

Les totaux dépensés ne sont pas stockés. Ils se calculent par une requête sur les recrues et leur équipement.

## Vérification

Le script a été exécuté dans l'environnement Docker, sur PostgreSQL 18.

| Vérification | Résultat |
|---|---|
| Exécution du script, deux fois de suite | 20 tables créées, script rejouable |
| Camp inconnu | Refusé |
| Taille de socle à zéro | Refusée |
| Arme à trois mains | Refusée |
| Catégorie d'équipement inconnue | Refusée |
| Équipement qui s'exige lui-même | Refusé |
| Liste variante d'elle-même | Refusée |
| Monnaie inconnue | Refusée |
| Disponibilité maximale inférieure au minimum | Refusée |
| Même combattant deux fois dans une liste | Refusé |
| Mode d'accès inconnu | Refusé |
| Budget en Glory Points négatif | Refusé |
| Changement de capacité sans nom ni capacité remplacée | Refusé |
| Équipement porté en zéro exemplaire | Refusé |
| Suppression d'un équipement d'armurerie porté par une recrue | Refusée |
| Suppression d'une liste suivie par un warband | Refusée |
| Suppression d'un compte | Warbands, recrues et équipements portés supprimés ; catalogue et listes intacts |

## Schéma Prisma

Le schéma [`backend/prisma/schema.prisma`](../../../backend/prisma/schema.prisma) et les migrations traduisent ce script. La migration initiale (FR-101) crée le premier modèle ; les deux suivantes (FR-102) ajoutent les listes de bande, les deux monnaies, les mots-clés, les profils complets et les capacités propres à une liste. Ils font référence pour le développement ; ce script reste la preuve du MPD dans le dossier.

Prisma ne sait pas décrire les contraintes CHECK ni les colonnes `GENERATED ALWAYS AS IDENTITY`. Les migrations générées ont donc été complétées à la main. Une comparaison des deux bases, l'une créée par ce script et l'autre par les migrations, ne montre que des écritures équivalentes : `now()` et `CURRENT_TIMESTAMP`, `timestamptz` et `timestamptz(6)`.

## Reste à faire

- **Droits d'accès à la base.** Le référentiel demande de définir les utilisateurs de la base et leurs droits. À prévoir avec l'environnement Docker : un compte applicatif limité à la lecture et à l'écriture des données, sans droit de modifier la structure.
- **Mise à jour de `updated_at`**, par l'application ou par un déclencheur.

## Hypothèse

Un combattant appartient à une seule faction. Les mercenaires, partagés entre factions, sont hors du MVP.
