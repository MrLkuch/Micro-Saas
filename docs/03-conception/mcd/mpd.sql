-- ForgeRoster — Modèle Physique de Données
-- SGBD cible : PostgreSQL 18
-- Ce script crée la structure complète de la base. Il est rejouable :
-- il supprime les tables existantes avant de les recréer.

BEGIN;

DROP TABLE IF EXISTS warband_special_rule, recruit_equipment, list_warrior_equipment, list_warrior_ability,
                     share_link, recruit, warband,
                     list_equipment, list_warrior, list_rule, warband_list,
                     equipment_keyword, warrior_keyword, warrior_ability,
                     special_rule, equipment, keyword, warrior, faction, account,
                     warrior_equipment
                     CASCADE;

-- ---------------------------------------------------------------------------
-- Comptes
-- ---------------------------------------------------------------------------

CREATE TABLE account (
    id            UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    email         VARCHAR(255) NOT NULL,
    username      VARCHAR(50)  NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role          VARCHAR(20)  NOT NULL DEFAULT 'PLAYER',
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    CONSTRAINT account_email_unique UNIQUE (email),
    CONSTRAINT account_username_unique UNIQUE (username),
    CONSTRAINT account_role_valid CHECK (role IN ('PLAYER', 'ADMIN'))
);

-- ---------------------------------------------------------------------------
-- Catalogue général (données de référence, gérées par l'administrateur)
-- ---------------------------------------------------------------------------

CREATE TABLE faction (
    id          INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    description TEXT,
    alignment   VARCHAR(10)  NOT NULL,
    CONSTRAINT faction_name_unique UNIQUE (name),
    CONSTRAINT faction_alignment_valid CHECK (alignment IN ('FAITHFUL', 'FALLEN'))
);

CREATE TABLE warrior (
    id            INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    description   TEXT,
    movement      SMALLINT     NOT NULL,
    movement_type VARCHAR(20)  NOT NULL DEFAULT 'INFANTRY',
    ranged        SMALLINT,
    melee         SMALLINT,
    armor         SMALLINT     NOT NULL DEFAULT 0,
    base_size     SMALLINT     NOT NULL,
    faction_id    INTEGER      NOT NULL,
    CONSTRAINT warrior_faction_fk FOREIGN KEY (faction_id) REFERENCES faction (id) ON DELETE RESTRICT,
    CONSTRAINT warrior_name_unique UNIQUE (faction_id, name),
    CONSTRAINT warrior_movement_positive CHECK (movement >= 0),
    CONSTRAINT warrior_base_size_positive CHECK (base_size > 0)
);

CREATE TABLE keyword (
    id          INTEGER     GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name        VARCHAR(50) NOT NULL,
    description TEXT,
    CONSTRAINT keyword_name_unique UNIQUE (name)
);

-- Mots-clés d'un combattant ; value porte le paramètre éventuel (REGENERATE 1)
CREATE TABLE warrior_keyword (
    warrior_id INTEGER     NOT NULL,
    keyword_id INTEGER     NOT NULL,
    value      VARCHAR(30),
    CONSTRAINT warrior_keyword_pk PRIMARY KEY (warrior_id, keyword_id),
    CONSTRAINT warrior_keyword_warrior_fk FOREIGN KEY (warrior_id) REFERENCES warrior (id) ON DELETE CASCADE,
    CONSTRAINT warrior_keyword_keyword_fk FOREIGN KEY (keyword_id) REFERENCES keyword (id) ON DELETE RESTRICT
);

CREATE TABLE warrior_ability (
    id          INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    description TEXT,
    warrior_id  INTEGER      NOT NULL,
    CONSTRAINT warrior_ability_warrior_fk FOREIGN KEY (warrior_id) REFERENCES warrior (id) ON DELETE CASCADE,
    CONSTRAINT warrior_ability_name_unique UNIQUE (warrior_id, name)
);

CREATE TABLE equipment (
    id                    INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name                  VARCHAR(100) NOT NULL,
    description           TEXT,
    category              VARCHAR(20)  NOT NULL,
    hands                 SMALLINT,
    range                 VARCHAR(20),
    dice_mod              SMALLINT     NOT NULL DEFAULT 0,
    injury_dice_mod       SMALLINT     NOT NULL DEFAULT 0,
    injury_mod            SMALLINT     NOT NULL DEFAULT 0,
    ranged_mod            SMALLINT     NOT NULL DEFAULT 0,
    armor_mod             SMALLINT     NOT NULL DEFAULT 0,
    is_headgear           BOOLEAN      NOT NULL DEFAULT FALSE,
    shield_combo          BOOLEAN      NOT NULL DEFAULT FALSE,
    has_bayonet_lug       BOOLEAN      NOT NULL DEFAULT FALSE,
    needs_bayonet_lug     BOOLEAN      NOT NULL DEFAULT FALSE,
    required_equipment_id INTEGER,
    CONSTRAINT equipment_name_unique UNIQUE (name),
    CONSTRAINT equipment_required_fk FOREIGN KEY (required_equipment_id) REFERENCES equipment (id) ON DELETE RESTRICT,
    CONSTRAINT equipment_category_valid CHECK (category IN ('RANGED', 'MELEE', 'GRENADE', 'SHIELD', 'ARMOUR', 'EQUIPMENT', 'SPECIAL')),
    CONSTRAINT equipment_hands_valid CHECK (hands IN (1, 2)),
    CONSTRAINT equipment_not_own_prerequisite CHECK (required_equipment_id <> id)
);

-- Mots-clés d'un équipement ; value porte le paramètre éventuel (BLAST 3")
CREATE TABLE equipment_keyword (
    equipment_id INTEGER     NOT NULL,
    keyword_id   INTEGER     NOT NULL,
    value        VARCHAR(30),
    CONSTRAINT equipment_keyword_pk PRIMARY KEY (equipment_id, keyword_id),
    CONSTRAINT equipment_keyword_equipment_fk FOREIGN KEY (equipment_id) REFERENCES equipment (id) ON DELETE CASCADE,
    CONSTRAINT equipment_keyword_keyword_fk FOREIGN KEY (keyword_id) REFERENCES keyword (id) ON DELETE RESTRICT
);

-- Règle choisie par le joueur pour son warband, ouverte à toutes les factions ou réservée à une seule
CREATE TABLE special_rule (
    id              INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    description     TEXT,
    movement_mod    SMALLINT     NOT NULL DEFAULT 0,
    melee_mod       SMALLINT     NOT NULL DEFAULT 0,
    ranged_mod      SMALLINT     NOT NULL DEFAULT 0,
    armor_mod       SMALLINT     NOT NULL DEFAULT 0,
    injury_dice_mod SMALLINT     NOT NULL DEFAULT 0,
    injury_mod      SMALLINT     NOT NULL DEFAULT 0,
    faction_id      INTEGER,
    CONSTRAINT special_rule_name_unique UNIQUE (name),
    CONSTRAINT special_rule_faction_fk FOREIGN KEY (faction_id) REFERENCES faction (id) ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------------
-- Listes de bande : la liste de base d'une faction et ses variantes
-- ---------------------------------------------------------------------------

CREATE TABLE warband_list (
    id              INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    description     TEXT,
    starting_ducats INTEGER      NOT NULL DEFAULT 700,
    starting_glory  INTEGER      NOT NULL DEFAULT 0,
    faction_id      INTEGER      NOT NULL,
    base_list_id    INTEGER,
    CONSTRAINT warband_list_name_unique UNIQUE (name),
    CONSTRAINT warband_list_faction_fk FOREIGN KEY (faction_id) REFERENCES faction (id) ON DELETE RESTRICT,
    CONSTRAINT warband_list_base_fk FOREIGN KEY (base_list_id) REFERENCES warband_list (id) ON DELETE RESTRICT,
    CONSTRAINT warband_list_ducats_positive CHECK (starting_ducats >= 0),
    CONSTRAINT warband_list_glory_positive CHECK (starting_glory >= 0),
    CONSTRAINT warband_list_not_own_base CHECK (base_list_id <> id)
);

-- Règles propres à une liste, appliquées d'office aux warbands de cette liste
CREATE TABLE list_rule (
    id              INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    description     TEXT,
    warband_list_id INTEGER      NOT NULL,
    CONSTRAINT list_rule_list_fk FOREIGN KEY (warband_list_id) REFERENCES warband_list (id) ON DELETE CASCADE,
    CONSTRAINT list_rule_name_unique UNIQUE (warband_list_id, name)
);

-- Combattant recrutable dans une liste, avec son coût et sa disponibilité dans cette liste
CREATE TABLE list_warrior (
    id              INTEGER     GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cost            INTEGER     NOT NULL,
    currency        VARCHAR(10) NOT NULL DEFAULT 'DUCAT',
    min_count       SMALLINT    NOT NULL DEFAULT 0,
    max_count       SMALLINT,
    ranged_override SMALLINT,
    melee_override  SMALLINT,
    armor_override  SMALLINT,
    warband_list_id INTEGER     NOT NULL,
    warrior_id      INTEGER     NOT NULL,
    CONSTRAINT list_warrior_list_fk FOREIGN KEY (warband_list_id) REFERENCES warband_list (id) ON DELETE CASCADE,
    CONSTRAINT list_warrior_warrior_fk FOREIGN KEY (warrior_id) REFERENCES warrior (id) ON DELETE RESTRICT,
    CONSTRAINT list_warrior_unique UNIQUE (warband_list_id, warrior_id),
    CONSTRAINT list_warrior_cost_positive CHECK (cost >= 0),
    CONSTRAINT list_warrior_currency_valid CHECK (currency IN ('DUCAT', 'GLORY')),
    CONSTRAINT list_warrior_min_positive CHECK (min_count >= 0),
    CONSTRAINT list_warrior_max_positive CHECK (max_count >= 1),
    CONSTRAINT list_warrior_count_range CHECK (max_count >= min_count)
);

-- Capacité propre à une liste pour un de ses combattants : name seul ajoute une capacité,
-- name et replaced_ability_id en remplacent une, replaced_ability_id seul en retire une
CREATE TABLE list_warrior_ability (
    id                  INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name                VARCHAR(100),
    description         TEXT,
    list_warrior_id     INTEGER      NOT NULL,
    replaced_ability_id INTEGER,
    CONSTRAINT list_warrior_ability_warrior_fk FOREIGN KEY (list_warrior_id) REFERENCES list_warrior (id) ON DELETE CASCADE,
    CONSTRAINT list_warrior_ability_replaced_fk FOREIGN KEY (replaced_ability_id) REFERENCES warrior_ability (id) ON DELETE CASCADE,
    CONSTRAINT list_warrior_ability_name_unique UNIQUE (list_warrior_id, name),
    CONSTRAINT list_warrior_ability_replaced_unique UNIQUE (list_warrior_id, replaced_ability_id),
    CONSTRAINT list_warrior_ability_not_empty CHECK (name IS NOT NULL OR replaced_ability_id IS NOT NULL)
);

-- Équipement de l'armurerie d'une liste, avec son coût et sa limite pour toute la bande
CREATE TABLE list_equipment (
    id              INTEGER     GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cost            INTEGER     NOT NULL,
    currency        VARCHAR(10) NOT NULL DEFAULT 'DUCAT',
    max_per_warband SMALLINT,
    warband_list_id INTEGER     NOT NULL,
    equipment_id    INTEGER     NOT NULL,
    CONSTRAINT list_equipment_list_fk FOREIGN KEY (warband_list_id) REFERENCES warband_list (id) ON DELETE CASCADE,
    CONSTRAINT list_equipment_equipment_fk FOREIGN KEY (equipment_id) REFERENCES equipment (id) ON DELETE RESTRICT,
    CONSTRAINT list_equipment_unique UNIQUE (warband_list_id, equipment_id),
    CONSTRAINT list_equipment_cost_positive CHECK (cost >= 0),
    CONSTRAINT list_equipment_currency_valid CHECK (currency IN ('DUCAT', 'GLORY')),
    CONSTRAINT list_equipment_max_positive CHECK (max_per_warband >= 1)
);

-- Équipement qu'un combattant d'une liste peut prendre (OPTIONAL), doit acheter (REQUIRED)
-- ou possède d'office et gratuitement (INNATE) (association ENTITLES)
CREATE TABLE list_warrior_equipment (
    list_warrior_id   INTEGER     NOT NULL,
    list_equipment_id INTEGER     NOT NULL,
    mode              VARCHAR(10) NOT NULL DEFAULT 'OPTIONAL',
    max_per_warband   SMALLINT,
    cost_override     INTEGER,
    CONSTRAINT list_warrior_equipment_pk PRIMARY KEY (list_warrior_id, list_equipment_id),
    CONSTRAINT list_warrior_equipment_warrior_fk FOREIGN KEY (list_warrior_id) REFERENCES list_warrior (id) ON DELETE CASCADE,
    CONSTRAINT list_warrior_equipment_equipment_fk FOREIGN KEY (list_equipment_id) REFERENCES list_equipment (id) ON DELETE CASCADE,
    CONSTRAINT list_warrior_equipment_mode_valid CHECK (mode IN ('OPTIONAL', 'REQUIRED', 'INNATE')),
    CONSTRAINT list_warrior_equipment_max_positive CHECK (max_per_warband >= 1),
    CONSTRAINT list_warrior_equipment_cost_positive CHECK (cost_override >= 0)
);

-- ---------------------------------------------------------------------------
-- Données des joueurs
-- ---------------------------------------------------------------------------

CREATE TABLE warband (
    id              UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(100) NOT NULL,
    ducat_budget    INTEGER      NOT NULL,
    glory_budget    INTEGER      NOT NULL DEFAULT 0,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT now(),
    account_id      UUID         NOT NULL,
    warband_list_id INTEGER      NOT NULL,
    CONSTRAINT warband_account_fk FOREIGN KEY (account_id) REFERENCES account (id) ON DELETE CASCADE,
    CONSTRAINT warband_list_fk FOREIGN KEY (warband_list_id) REFERENCES warband_list (id) ON DELETE RESTRICT,
    CONSTRAINT warband_budget_positive CHECK (ducat_budget > 0),
    CONSTRAINT warband_glory_positive CHECK (glory_budget >= 0)
);

CREATE TABLE recruit (
    id              UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    quantity        SMALLINT     NOT NULL DEFAULT 1,
    nickname        VARCHAR(100),
    warband_id      UUID         NOT NULL,
    list_warrior_id INTEGER      NOT NULL,
    CONSTRAINT recruit_warband_fk FOREIGN KEY (warband_id) REFERENCES warband (id) ON DELETE CASCADE,
    CONSTRAINT recruit_list_warrior_fk FOREIGN KEY (list_warrior_id) REFERENCES list_warrior (id) ON DELETE RESTRICT,
    CONSTRAINT recruit_quantity_positive CHECK (quantity >= 1)
);

-- Équipement porté par une recrue ; quantity permet par exemple deux pistolets (association CARRIES)
CREATE TABLE recruit_equipment (
    recruit_id        UUID     NOT NULL,
    list_equipment_id INTEGER  NOT NULL,
    quantity          SMALLINT NOT NULL DEFAULT 1,
    CONSTRAINT recruit_equipment_pk PRIMARY KEY (recruit_id, list_equipment_id),
    CONSTRAINT recruit_equipment_recruit_fk FOREIGN KEY (recruit_id) REFERENCES recruit (id) ON DELETE CASCADE,
    CONSTRAINT recruit_equipment_equipment_fk FOREIGN KEY (list_equipment_id) REFERENCES list_equipment (id) ON DELETE RESTRICT,
    CONSTRAINT recruit_equipment_quantity_positive CHECK (quantity >= 1)
);

-- Règles spéciales choisies pour un warband (association APPLIES)
CREATE TABLE warband_special_rule (
    warband_id      UUID    NOT NULL,
    special_rule_id INTEGER NOT NULL,
    CONSTRAINT warband_special_rule_pk PRIMARY KEY (warband_id, special_rule_id),
    CONSTRAINT warband_special_rule_warband_fk FOREIGN KEY (warband_id) REFERENCES warband (id) ON DELETE CASCADE,
    CONSTRAINT warband_special_rule_rule_fk FOREIGN KEY (special_rule_id) REFERENCES special_rule (id) ON DELETE RESTRICT
);

CREATE TABLE share_link (
    id         INTEGER     GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    token      VARCHAR(64) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    expires_at TIMESTAMPTZ NOT NULL,
    is_active  BOOLEAN     NOT NULL DEFAULT TRUE,
    warband_id UUID        NOT NULL,
    CONSTRAINT share_link_warband_fk FOREIGN KEY (warband_id) REFERENCES warband (id) ON DELETE CASCADE,
    CONSTRAINT share_link_token_unique UNIQUE (token),
    CONSTRAINT share_link_expiration_valid CHECK (expires_at > created_at)
);

-- ---------------------------------------------------------------------------
-- Index
-- PostgreSQL indexe automatiquement les clés primaires et les contraintes
-- UNIQUE, mais pas les clés étrangères. On les indexe là où une requête
-- fréquente filtre dessus.
-- ---------------------------------------------------------------------------

CREATE INDEX warband_account_idx ON warband (account_id);
CREATE INDEX warband_list_idx ON warband (warband_list_id);
CREATE INDEX recruit_warband_idx ON recruit (warband_id);
CREATE INDEX recruit_list_warrior_idx ON recruit (list_warrior_id);
CREATE INDEX warrior_faction_idx ON warrior (faction_id);
CREATE INDEX warrior_keyword_keyword_idx ON warrior_keyword (keyword_id);
CREATE INDEX equipment_keyword_keyword_idx ON equipment_keyword (keyword_id);
CREATE INDEX warband_list_faction_idx ON warband_list (faction_id);
CREATE INDEX list_warrior_warrior_idx ON list_warrior (warrior_id);
CREATE INDEX list_equipment_equipment_idx ON list_equipment (equipment_id);
CREATE INDEX list_warrior_equipment_equip_idx ON list_warrior_equipment (list_equipment_id);
CREATE INDEX list_warrior_ability_replaced_idx ON list_warrior_ability (replaced_ability_id);
CREATE INDEX share_link_warband_idx ON share_link (warband_id);
CREATE INDEX recruit_equipment_equip_idx ON recruit_equipment (list_equipment_id);
CREATE INDEX special_rule_faction_idx ON special_rule (faction_id);

COMMIT;
