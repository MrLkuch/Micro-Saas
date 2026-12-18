# MLD — Modèle Logique de Données

Deuxième étape de la méthode Merise. Le MLD transforme le [MCD](mcd.md) en tables relationnelles : les entités deviennent des tables, les identifiants deviennent des clés primaires, et les associations deviennent des clés étrangères ou des tables de jointure.

## Règles de passage appliquées

1. **Une entité devient une table.** Son identifiant devient la clé primaire.
2. **Une association 1,1 — 0,N devient une clé étrangère**, placée dans la table du côté 1,1. Exemple : un warband a un seul créateur, donc `warband` reçoit `account_id`.
3. **Une association 0,1 — 0,N devient une clé étrangère facultative**, placée du côté 0,1. Exemple : une règle spéciale peut être réservée à une faction, donc `special_rule` reçoit `faction_id`, qui peut rester vide.
4. **Une association 0,N — 0,N devient une table de jointure.** Sa clé primaire est composée des deux clés étrangères, et elle reçoit les attributs de l'association. Exemple : CARRIES devient `recruit_equipment`, avec `quantity`.

| Association du MCD | Cardinalités | Traduction |
|---|---|---|
| CREATES | 0,N — 1,1 | Clé étrangère `account_id` dans `warband` |
| OFFERS | 0,N — 1,1 | Clé étrangère `faction_id` dans `warrior` |
| HAS_KEYWORD | 0,N — 0,N | Table de jointure `warrior_keyword`, avec `value` |
| HAS_ABILITY | 0,N — 1,1 | Clé étrangère `warrior_id` dans `warrior_ability` |
| GRANTS | 0,N — 0,N | Table de jointure `equipment_keyword`, avec `value` |
| REQUIRES | 0,1 — 0,N | Clé étrangère facultative `required_equipment_id` dans `equipment` |
| RESERVED FOR | 0,1 — 0,N | Clé étrangère facultative `faction_id` dans `special_rule` |
| PUBLISHES | 0,N — 1,1 | Clé étrangère `faction_id` dans `warband_list` |
| VARIANT OF | 0,1 — 0,N | Clé étrangère facultative `base_list_id` dans `warband_list` |
| DEFINES | 0,N — 1,1 | Clé étrangère `warband_list_id` dans `list_rule` |
| ENLISTS | 0,N — 1,1 | Clé étrangère `warband_list_id` dans `list_warrior` |
| IS | 0,N — 1,1 | Clé étrangère `warrior_id` dans `list_warrior` |
| MODIFIES | 0,N — 1,1 | Clé étrangère `list_warrior_id` dans `list_warrior_ability` |
| REPLACES | 0,1 — 0,N | Clé étrangère facultative `replaced_ability_id` dans `list_warrior_ability` |
| STOCKS | 0,N — 1,1 | Clé étrangère `warband_list_id` dans `list_equipment` |
| SUPPLIES | 0,N — 1,1 | Clé étrangère `equipment_id` dans `list_equipment` |
| ENTITLES | 0,N — 0,N | Table de jointure `list_warrior_equipment`, avec `mode`, `max_per_warband` et `cost_override` |
| FOLLOWS | 1,1 — 0,N | Clé étrangère `warband_list_id` dans `warband` |
| CONTAINS | 0,N — 1,1 | Clé étrangère `warband_id` dans `recruit` |
| INSTANTIATES | 0,N — 1,1 | Clé étrangère `list_warrior_id` dans `recruit` |
| CARRIES | 0,N — 0,N | Table de jointure `recruit_equipment`, avec `quantity` |
| APPLIES | 0,N — 0,N | Table de jointure `warband_special_rule` |
| GENERATES | 0,N — 1,1 | Clé étrangère `warband_id` dans `share_link` |

## Schéma relationnel

Clé primaire en **gras**, clé étrangère précédée de `#`.

- **account** (**id**, email, username, password_hash, role, created_at)
- **faction** (**id**, name, description, alignment)
- **warrior** (**id**, name, description, movement, movement_type, ranged, melee, armor, base_size, #faction_id)
- **keyword** (**id**, name, description)
- **warrior_keyword** (**#warrior_id**, **#keyword_id**, value)
- **warrior_ability** (**id**, name, description, #warrior_id)
- **equipment** (**id**, name, description, category, hands, range, dice_mod, injury_dice_mod, injury_mod, ranged_mod, armor_mod, is_headgear, shield_combo, has_bayonet_lug, needs_bayonet_lug, #required_equipment_id)
- **equipment_keyword** (**#equipment_id**, **#keyword_id**, value)
- **special_rule** (**id**, name, description, movement_mod, melee_mod, ranged_mod, armor_mod, injury_dice_mod, injury_mod, #faction_id)
- **warband_list** (**id**, name, description, starting_ducats, starting_glory, #faction_id, #base_list_id)
- **list_rule** (**id**, name, description, #warband_list_id)
- **list_warrior** (**id**, cost, currency, min_count, max_count, ranged_override, melee_override, armor_override, #warband_list_id, #warrior_id)
- **list_warrior_ability** (**id**, name, description, #list_warrior_id, #replaced_ability_id)
- **list_equipment** (**id**, cost, currency, max_per_warband, #warband_list_id, #equipment_id)
- **list_warrior_equipment** (**#list_warrior_id**, **#list_equipment_id**, mode, max_per_warband, cost_override)
- **warband** (**id**, name, ducat_budget, glory_budget, created_at, updated_at, #account_id, #warband_list_id)
- **recruit** (**id**, quantity, nickname, #warband_id, #list_warrior_id)
- **recruit_equipment** (**#recruit_id**, **#list_equipment_id**, quantity)
- **warband_special_rule** (**#warband_id**, **#special_rule_id**)
- **share_link** (**id**, token, created_at, expires_at, is_active, #warband_id)

Le modèle passe de 15 entités à 20 tables : les 15 entités, plus une table de jointure pour chacune des 5 associations de plusieurs à plusieurs.

## Diagramme

Les liens portent le nom de la clé étrangère. Le détail des colonnes et de leurs types figure dans le [MPD](mpd.md).

```mermaid
erDiagram
    account ||--o{ warband : "account_id"
    faction ||--o{ warrior : "faction_id"
    faction |o--o{ special_rule : "faction_id"
    faction ||--o{ warband_list : "faction_id"
    warband_list |o--o{ warband_list : "base_list_id"
    warrior ||--o{ warrior_keyword : "warrior_id"
    keyword ||--o{ warrior_keyword : "keyword_id"
    warrior ||--o{ warrior_ability : "warrior_id"
    equipment ||--o{ equipment_keyword : "equipment_id"
    keyword ||--o{ equipment_keyword : "keyword_id"
    equipment |o--o{ equipment : "required_equipment_id"
    warband_list ||--o{ list_rule : "warband_list_id"
    warband_list ||--o{ list_warrior : "warband_list_id"
    warrior ||--o{ list_warrior : "warrior_id"
    list_warrior ||--o{ list_warrior_ability : "list_warrior_id"
    warrior_ability |o--o{ list_warrior_ability : "replaced_ability_id"
    warband_list ||--o{ list_equipment : "warband_list_id"
    equipment ||--o{ list_equipment : "equipment_id"
    list_warrior ||--o{ list_warrior_equipment : "list_warrior_id"
    list_equipment ||--o{ list_warrior_equipment : "list_equipment_id"
    warband_list ||--o{ warband : "warband_list_id"
    warband ||--o{ recruit : "warband_id"
    list_warrior ||--o{ recruit : "list_warrior_id"
    recruit ||--o{ recruit_equipment : "recruit_id"
    list_equipment ||--o{ recruit_equipment : "list_equipment_id"
    warband ||--o{ warband_special_rule : "warband_id"
    special_rule ||--o{ warband_special_rule : "special_rule_id"
    warband ||--o{ share_link : "warband_id"
```

## Règles de nommage

- Noms de tables et de colonnes en anglais, en minuscules, mots séparés par un tiret bas.
- La table des comptes s'appelle `account`, car `user` est un mot réservé en PostgreSQL.
- Nom de table au singulier.
- Clé primaire nommée `id`.
- Clé étrangère nommée `<table référencée>_id`, sauf quand le nom de la table ne suffit pas à dire son rôle (`base_list_id`, `required_equipment_id`, `replaced_ability_id`).
- Table de jointure nommée d'après les deux tables qu'elle relie.

## Normalisation

Le schéma respecte les trois premières formes normales.

- **1FN** : chaque colonne contient une seule valeur. Les mots-clés d'un combattant ne sont pas une liste dans une colonne, mais des lignes dans `warrior_keyword`.
- **2FN** : dans les tables de jointure, les attributs dépendent de toute la clé. La quantité de `recruit_equipment` dépend de la recrue et de l'équipement à la fois.
- **3FN** : aucune colonne ne dépend d'une autre colonne non clé. Les Ducats et Glory Points dépensés ne sont pas stockés dans `warband`, puisqu'ils se déduisent des recrues et de leur équipement.

## Hypothèse

Un combattant appartient à une seule faction. Les mercenaires, partagés entre factions, sont hors du MVP. Pour les ajouter, `faction_id` dans `warrior` deviendrait une table de jointure.
