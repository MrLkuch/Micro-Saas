# MCD — Modèle Conceptuel de Données

Première étape de la méthode Merise. Le MCD décrit les entités du domaine, leurs attributs et leurs associations, sans détail technique : pas de clé étrangère, pas de type de colonne, pas de table de jointure. Ces éléments apparaîtront au MLD puis au MPD. Les noms d'entités, d'attributs et d'associations sont en anglais, comme le code.

## Entités et attributs

L'identifiant de chaque entité est en gras.

| Entité | Attributs | Rôle |
|---|---|---|
| ACCOUNT | **id_account**, email, username, password_hash, role, created_at | Compte d'un joueur ou d'un administrateur |
| FACTION | **id_faction**, name, description, alignment | Faction du jeu, Fidèle ou Déchue |
| WARRIOR | **id_warrior**, name, description, movement, movement_type, ranged, melee, armor, base_size | Profil de référence d'un combattant |
| KEYWORD | **id_keyword**, name, description | Mot-clé du jeu (ELITE, HEAVY, BLAST…) |
| WARRIOR_ABILITY | **id_warrior_ability**, name, description | Capacité d'un combattant |
| EQUIPMENT | **id_equipment**, name, description, category, hands, range, dice_mod, injury_dice_mod, injury_mod, ranged_mod, armor_mod, is_headgear, shield_combo, has_bayonet_lug, needs_bayonet_lug | Arme, bouclier, armure, matériel ou option achetée |
| SPECIAL_RULE | **id_special_rule**, name, description, movement_mod, melee_mod, ranged_mod, armor_mod, injury_dice_mod, injury_mod | Bonus ou malus choisi par le joueur pour un warband |
| WARBAND_LIST | **id_warband_list**, name, description, starting_ducats, starting_glory | Liste de bande : la liste de base d'une faction ou une de ses variantes |
| LIST_RULE | **id_list_rule**, name, description | Règle propre à une liste, appliquée d'office |
| LIST_WARRIOR | **id_list_warrior**, cost, currency, min_count, max_count, ranged_override, melee_override, armor_override | Combattant recrutable dans une liste, avec son coût et sa disponibilité |
| LIST_WARRIOR_ABILITY | **id_list_warrior_ability**, name, description | Capacité ajoutée, remplacée ou retirée pour un combattant d'une liste |
| LIST_EQUIPMENT | **id_list_equipment**, cost, currency, max_per_warband | Équipement de l'armurerie d'une liste, avec son coût et sa limite |
| WARBAND | **id_warband**, name, ducat_budget, glory_budget, created_at, updated_at | Bande de guerre d'un joueur |
| RECRUIT | **id_recruit**, quantity, nickname | Combattant d'une liste placé dans un warband |
| SHARE_LINK | **id_share_link**, token, created_at, expires_at, is_active | Lien de partage d'un warband |

## Associations et cardinalités

Une cardinalité se lit depuis l'entité : « un ACCOUNT crée entre 0 et N WARBAND ».

| Association | Entité A | Cardinalité A | Entité B | Cardinalité B | Lecture |
|---|---|---|---|---|---|
| CREATES | ACCOUNT | 0,N | WARBAND | 1,1 | Un utilisateur crée zéro ou plusieurs warbands ; un warband a un seul créateur |
| OFFERS | FACTION | 0,N | WARRIOR | 1,1 | Une faction propose plusieurs combattants ; un combattant appartient à une seule faction |
| HAS_KEYWORD (value) | WARRIOR | 0,N | KEYWORD | 0,N | Un combattant porte plusieurs mots-clés, avec un paramètre éventuel |
| HAS_ABILITY | WARRIOR | 0,N | WARRIOR_ABILITY | 1,1 | Une capacité appartient à un seul combattant |
| GRANTS (value) | EQUIPMENT | 0,N | KEYWORD | 0,N | Un équipement donne plusieurs mots-clés, avec un paramètre éventuel |
| REQUIRES | EQUIPMENT | 0,1 | EQUIPMENT | 0,N | Un équipement peut en exiger un autre |
| RESERVED FOR | SPECIAL_RULE | 0,1 | FACTION | 0,N | Une règle est réservée à une faction au plus ; sans lien, elle vaut pour toutes |
| PUBLISHES | FACTION | 0,N | WARBAND_LIST | 1,1 | Une faction a une liste de base et des variantes |
| VARIANT OF | WARBAND_LIST | 0,1 | WARBAND_LIST | 0,N | Une variante est tirée d'une liste de base |
| DEFINES | WARBAND_LIST | 0,N | LIST_RULE | 1,1 | Une liste a ses propres règles |
| ENLISTS | WARBAND_LIST | 0,N | LIST_WARRIOR | 1,1 | Une liste propose plusieurs combattants |
| IS | WARRIOR | 0,N | LIST_WARRIOR | 1,1 | Une entrée de liste correspond à un seul combattant |
| MODIFIES | LIST_WARRIOR | 0,N | LIST_WARRIOR_ABILITY | 1,1 | Une entrée de liste peut changer les capacités du combattant |
| REPLACES | LIST_WARRIOR_ABILITY | 0,1 | WARRIOR_ABILITY | 0,N | Un changement remplace ou retire au plus une capacité du profil |
| STOCKS | WARBAND_LIST | 0,N | LIST_EQUIPMENT | 1,1 | Une liste a son armurerie |
| SUPPLIES | EQUIPMENT | 0,N | LIST_EQUIPMENT | 1,1 | Une entrée d'armurerie correspond à un seul équipement |
| ENTITLES (mode, max_per_warband, cost_override) | LIST_WARRIOR | 0,N | LIST_EQUIPMENT | 0,N | Ce qu'un combattant d'une liste peut prendre, doit acheter ou possède d'office |
| FOLLOWS | WARBAND | 1,1 | WARBAND_LIST | 0,N | Un warband suit une seule liste |
| CONTAINS | WARBAND | 0,N | RECRUIT | 1,1 | Un warband regroupe plusieurs recrues ; une recrue est dans un seul warband |
| INSTANTIATES | LIST_WARRIOR | 0,N | RECRUIT | 1,1 | Une recrue correspond à une seule entrée de liste |
| CARRIES (quantity) | RECRUIT | 0,N | LIST_EQUIPMENT | 0,N | Une recrue porte plusieurs équipements, en un ou plusieurs exemplaires |
| APPLIES | WARBAND | 0,N | SPECIAL_RULE | 0,N | Un warband applique plusieurs règles, et inversement |
| GENERATES | WARBAND | 0,N | SHARE_LINK | 1,1 | Un warband génère plusieurs liens ; un lien concerne un seul warband |

## Schéma

![Modèle Conceptuel de Données](mcd.svg)

## Choix de modélisation

**Le catalogue général et les listes de bande sont séparés.** WARRIOR et EQUIPMENT décrivent un profil, identique partout. LIST_WARRIOR et LIST_EQUIPMENT disent ce qu'une liste en fait : prix, monnaie, disponibilité, limite. Le même Machine Gun coûte 2 Glory Points dans la liste de base des Trench Pilgrims et 40 Ducats dans la variante War Pilgrimage of Saint Methodius.

**Une variante est une liste à part entière.** Elle reprend les entrées de sa liste de base et en modifie certaines : coût, disponibilité, armurerie, équipement obligatoire. VARIANT OF garde le lien avec la liste d'origine, pour regrouper les listes à l'écran. Recopier les entrées évite de calculer une liste par héritage à chaque lecture.

**Deux monnaies.** Un combattant ou un équipement coûte des Ducats ou des Glory Points, indiqués par `currency`. Le warband a un budget pour chacune.

**Une liste peut changer les capacités d'un combattant.** LIST_WARRIOR_ABILITY couvre trois cas. Avec un nom seul, la capacité s'ajoute au profil. Avec un nom et REPLACES, elle remplace une capacité du profil : dans la Cavalcade of the Tenth Plague, le War Prophet échange Laying on of Hands contre Day of His Wrath. Avec REPLACES seul, la capacité est retirée : dans la War Pilgrimage of Saint Methodius, l'Anchorite Shrine perd Broken on the Wheel. Le profil du combattant reste le même pour toutes les listes.

**ENTITLES porte trois façons d'obtenir un équipement.** OPTIONAL : le joueur peut l'acheter. REQUIRED : il doit l'acheter, comme l'armure standard des Stigmatic Nuns de Saint Methodius. INNATE : le combattant le possède d'office et gratuitement, comme la Communicant Cross. `max_per_warband` limite le nombre de combattants de ce type qui le portent, `cost_override` donne un prix propre à ce combattant.

**Les options achetées sont des équipements de catégorie SPECIAL.** Zealot Strength donne le mot-clé STRONG pour 5 Ducats. La traiter comme un équipement réutilise le coût, la limite et les droits d'accès, sans entité de plus.

**Les mots-clés sont une entité.** Ils sont nombreux et partagés entre combattants et équipements. Certains ont un paramètre (REGENERATE 1, BLAST 3"), porté par l'association. Les modificateurs chiffrés d'une arme restent des attributs, car le calculateur s'en sert : `dice_mod` sur le jet de réussite, `injury_dice_mod` en dés sur le jet de blessure, `injury_mod` sur son résultat.

**Un profil peut contenir « - ».** Un combattant sans attaque de tir a un `ranged` vide, ce qui n'est pas la même chose que +0. Une liste peut changer une caractéristique avec les attributs `*_override`.

**Les règles de port sont lues à partir des attributs de l'équipement.** `category` et `hands` disent combien d'armes un combattant peut porter. `is_headgear`, `shield_combo`, `has_bayonet_lug`, `needs_bayonet_lug` et REQUIRES portent les autres conditions du livre de règles.

**WARRIOR et RECRUIT sont deux entités distinctes.** Le combattant est la fiche de référence, identique pour tous les joueurs. La recrue est son exemplaire dans un warband précis, avec sa quantité, son surnom et son propre équipement.

**Les Ducats et Glory Points dépensés ne sont pas des attributs du warband.** Ils se calculent à partir des recrues et de leur équipement. Les stocker créerait un risque d'incohérence.

**RESERVED FOR est facultative.** Certaines règles spéciales appartiennent à une faction, d'autres valent pour toutes.

**Une recrue groupée porte le même équipement.** Une recrue de quantité 3 désigne trois combattants identiques. Pour les équiper différemment, le joueur crée plusieurs recrues.

**Le rôle est un attribut de l'utilisateur.** Deux valeurs suffisent, une entité ROLE séparée serait disproportionnée.

**L'adversaire n'apparaît pas.** Il n'a pas de compte et n'enregistre rien : il accède à un warband par le jeton d'un SHARE_LINK.

## Hors MVP

Les mercenaires et les règles de campagne (expérience, blessures, promotions) ne sont pas modélisés. Les mercenaires sont les seuls combattants partagés entre factions : les écarter permet de garder un combattant dans une seule faction.
