-- Listes de bande, deux monnaies, mots-clés et profils complets (FR-102).
-- Migration générée par prisma migrate diff à partir de schema.prisma, puis complétée
-- à la main pour suivre le MPD (docs/03-conception/mcd/mpd.sql) :
-- clés entières en GENERATED ALWAYS AS IDENTITY, contraintes UNIQUE et contraintes CHECK.
-- Les CHECK des colonnes supprimées disparaissent avec elles.

-- DropForeignKey
ALTER TABLE "recruit" DROP CONSTRAINT "recruit_warrior_fk";

-- DropForeignKey
ALTER TABLE "recruit_equipment" DROP CONSTRAINT "recruit_equipment_equipment_fk";

-- DropForeignKey
ALTER TABLE "warband" DROP CONSTRAINT "warband_faction_fk";

-- DropForeignKey
ALTER TABLE "warrior_equipment" DROP CONSTRAINT "warrior_equipment_equipment_fk";

-- DropForeignKey
ALTER TABLE "warrior_equipment" DROP CONSTRAINT "warrior_equipment_warrior_fk";

-- DropIndex
DROP INDEX "recruit_equipment_equip_idx";

-- AlterTable
ALTER TABLE "equipment" DROP COLUMN "ducat_cost",
DROP COLUMN "melee_mod",
DROP COLUMN "movement_mod",
DROP COLUMN "type",
ADD COLUMN     "category" VARCHAR(20) NOT NULL,
ADD COLUMN     "dice_mod" SMALLINT NOT NULL DEFAULT 0,
ADD COLUMN     "hands" SMALLINT,
ADD COLUMN     "has_bayonet_lug" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "is_headgear" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "needs_bayonet_lug" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "range" VARCHAR(20),
ADD COLUMN     "required_equipment_id" INTEGER,
ADD COLUMN     "shield_combo" BOOLEAN NOT NULL DEFAULT false;

-- AlterTable
ALTER TABLE "faction" ADD COLUMN     "alignment" VARCHAR(10) NOT NULL;

-- AlterTable
ALTER TABLE "recruit" DROP COLUMN "warrior_id",
ADD COLUMN     "list_warrior_id" INTEGER NOT NULL;

-- AlterTable
ALTER TABLE "recruit_equipment" DROP CONSTRAINT "recruit_equipment_pk",
DROP COLUMN "equipment_id",
ADD COLUMN     "list_equipment_id" INTEGER NOT NULL,
ADD COLUMN     "quantity" SMALLINT NOT NULL DEFAULT 1,
ADD CONSTRAINT "recruit_equipment_pk" PRIMARY KEY ("recruit_id", "list_equipment_id");

-- AlterTable
ALTER TABLE "warband" DROP COLUMN "faction_id",
ADD COLUMN     "glory_budget" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN     "warband_list_id" INTEGER NOT NULL;

-- AlterTable
ALTER TABLE "warrior" DROP COLUMN "category",
DROP COLUMN "ducat_cost",
DROP COLUMN "max_availability",
DROP COLUMN "min_availability",
ADD COLUMN     "base_size" SMALLINT NOT NULL,
ADD COLUMN     "movement_type" VARCHAR(20) NOT NULL DEFAULT 'INFANTRY',
ALTER COLUMN "movement" DROP DEFAULT,
ALTER COLUMN "melee" DROP NOT NULL,
ALTER COLUMN "melee" DROP DEFAULT,
ALTER COLUMN "ranged" DROP NOT NULL,
ALTER COLUMN "ranged" DROP DEFAULT;

-- DropTable
DROP TABLE "warrior_equipment";

-- CreateTable
CREATE TABLE "keyword" (
    "id" INTEGER GENERATED ALWAYS AS IDENTITY,
    "name" VARCHAR(50) NOT NULL,
    "description" TEXT,

    CONSTRAINT "keyword_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "warrior_keyword" (
    "warrior_id" INTEGER NOT NULL,
    "keyword_id" INTEGER NOT NULL,
    "value" VARCHAR(30),

    CONSTRAINT "warrior_keyword_pk" PRIMARY KEY ("warrior_id","keyword_id")
);

-- CreateTable
CREATE TABLE "warrior_ability" (
    "id" INTEGER GENERATED ALWAYS AS IDENTITY,
    "name" VARCHAR(100) NOT NULL,
    "description" TEXT,
    "warrior_id" INTEGER NOT NULL,

    CONSTRAINT "warrior_ability_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "equipment_keyword" (
    "equipment_id" INTEGER NOT NULL,
    "keyword_id" INTEGER NOT NULL,
    "value" VARCHAR(30),

    CONSTRAINT "equipment_keyword_pk" PRIMARY KEY ("equipment_id","keyword_id")
);

-- CreateTable
CREATE TABLE "warband_list" (
    "id" INTEGER GENERATED ALWAYS AS IDENTITY,
    "name" VARCHAR(100) NOT NULL,
    "description" TEXT,
    "starting_ducats" INTEGER NOT NULL DEFAULT 700,
    "starting_glory" INTEGER NOT NULL DEFAULT 0,
    "faction_id" INTEGER NOT NULL,
    "base_list_id" INTEGER,

    CONSTRAINT "warband_list_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "list_rule" (
    "id" INTEGER GENERATED ALWAYS AS IDENTITY,
    "name" VARCHAR(100) NOT NULL,
    "description" TEXT,
    "warband_list_id" INTEGER NOT NULL,

    CONSTRAINT "list_rule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "list_warrior" (
    "id" INTEGER GENERATED ALWAYS AS IDENTITY,
    "cost" INTEGER NOT NULL,
    "currency" VARCHAR(10) NOT NULL DEFAULT 'DUCAT',
    "min_count" SMALLINT NOT NULL DEFAULT 0,
    "max_count" SMALLINT,
    "ranged_override" SMALLINT,
    "melee_override" SMALLINT,
    "armor_override" SMALLINT,
    "warband_list_id" INTEGER NOT NULL,
    "warrior_id" INTEGER NOT NULL,

    CONSTRAINT "list_warrior_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "list_equipment" (
    "id" INTEGER GENERATED ALWAYS AS IDENTITY,
    "cost" INTEGER NOT NULL,
    "currency" VARCHAR(10) NOT NULL DEFAULT 'DUCAT',
    "max_per_warband" SMALLINT,
    "warband_list_id" INTEGER NOT NULL,
    "equipment_id" INTEGER NOT NULL,

    CONSTRAINT "list_equipment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "list_warrior_equipment" (
    "list_warrior_id" INTEGER NOT NULL,
    "list_equipment_id" INTEGER NOT NULL,
    "mode" VARCHAR(10) NOT NULL DEFAULT 'OPTIONAL',
    "max_per_warband" SMALLINT,
    "cost_override" INTEGER,

    CONSTRAINT "list_warrior_equipment_pk" PRIMARY KEY ("list_warrior_id","list_equipment_id")
);

-- AddUniqueConstraint
ALTER TABLE "keyword" ADD CONSTRAINT "keyword_name_unique" UNIQUE ("name");

-- CreateIndex
CREATE INDEX "warrior_keyword_keyword_idx" ON "warrior_keyword"("keyword_id");

-- AddUniqueConstraint
ALTER TABLE "warrior_ability" ADD CONSTRAINT "warrior_ability_name_unique" UNIQUE ("warrior_id", "name");

-- CreateIndex
CREATE INDEX "equipment_keyword_keyword_idx" ON "equipment_keyword"("keyword_id");

-- AddUniqueConstraint
ALTER TABLE "warband_list" ADD CONSTRAINT "warband_list_name_unique" UNIQUE ("name");

-- CreateIndex
CREATE INDEX "warband_list_faction_idx" ON "warband_list"("faction_id");

-- AddUniqueConstraint
ALTER TABLE "list_rule" ADD CONSTRAINT "list_rule_name_unique" UNIQUE ("warband_list_id", "name");

-- CreateIndex
CREATE INDEX "list_warrior_warrior_idx" ON "list_warrior"("warrior_id");

-- AddUniqueConstraint
ALTER TABLE "list_warrior" ADD CONSTRAINT "list_warrior_unique" UNIQUE ("warband_list_id", "warrior_id");

-- CreateIndex
CREATE INDEX "list_equipment_equipment_idx" ON "list_equipment"("equipment_id");

-- AddUniqueConstraint
ALTER TABLE "list_equipment" ADD CONSTRAINT "list_equipment_unique" UNIQUE ("warband_list_id", "equipment_id");

-- CreateIndex
CREATE INDEX "list_warrior_equipment_equip_idx" ON "list_warrior_equipment"("list_equipment_id");

-- CreateIndex
CREATE INDEX "recruit_list_warrior_idx" ON "recruit"("list_warrior_id");

-- CreateIndex
CREATE INDEX "recruit_equipment_equip_idx" ON "recruit_equipment"("list_equipment_id");

-- CreateIndex
CREATE INDEX "warband_list_idx" ON "warband"("warband_list_id");

-- AddForeignKey
ALTER TABLE "warrior_keyword" ADD CONSTRAINT "warrior_keyword_warrior_fk" FOREIGN KEY ("warrior_id") REFERENCES "warrior"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "warrior_keyword" ADD CONSTRAINT "warrior_keyword_keyword_fk" FOREIGN KEY ("keyword_id") REFERENCES "keyword"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "warrior_ability" ADD CONSTRAINT "warrior_ability_warrior_fk" FOREIGN KEY ("warrior_id") REFERENCES "warrior"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "equipment" ADD CONSTRAINT "equipment_required_fk" FOREIGN KEY ("required_equipment_id") REFERENCES "equipment"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "equipment_keyword" ADD CONSTRAINT "equipment_keyword_equipment_fk" FOREIGN KEY ("equipment_id") REFERENCES "equipment"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "equipment_keyword" ADD CONSTRAINT "equipment_keyword_keyword_fk" FOREIGN KEY ("keyword_id") REFERENCES "keyword"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "warband_list" ADD CONSTRAINT "warband_list_faction_fk" FOREIGN KEY ("faction_id") REFERENCES "faction"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "warband_list" ADD CONSTRAINT "warband_list_base_fk" FOREIGN KEY ("base_list_id") REFERENCES "warband_list"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "list_rule" ADD CONSTRAINT "list_rule_list_fk" FOREIGN KEY ("warband_list_id") REFERENCES "warband_list"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "list_warrior" ADD CONSTRAINT "list_warrior_list_fk" FOREIGN KEY ("warband_list_id") REFERENCES "warband_list"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "list_warrior" ADD CONSTRAINT "list_warrior_warrior_fk" FOREIGN KEY ("warrior_id") REFERENCES "warrior"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "list_equipment" ADD CONSTRAINT "list_equipment_list_fk" FOREIGN KEY ("warband_list_id") REFERENCES "warband_list"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "list_equipment" ADD CONSTRAINT "list_equipment_equipment_fk" FOREIGN KEY ("equipment_id") REFERENCES "equipment"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "list_warrior_equipment" ADD CONSTRAINT "list_warrior_equipment_warrior_fk" FOREIGN KEY ("list_warrior_id") REFERENCES "list_warrior"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "list_warrior_equipment" ADD CONSTRAINT "list_warrior_equipment_equipment_fk" FOREIGN KEY ("list_equipment_id") REFERENCES "list_equipment"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "warband" ADD CONSTRAINT "warband_list_fk" FOREIGN KEY ("warband_list_id") REFERENCES "warband_list"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "recruit" ADD CONSTRAINT "recruit_list_warrior_fk" FOREIGN KEY ("list_warrior_id") REFERENCES "list_warrior"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "recruit_equipment" ADD CONSTRAINT "recruit_equipment_equipment_fk" FOREIGN KEY ("list_equipment_id") REFERENCES "list_equipment"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- ---------------------------------------------------------------------------
-- Contraintes CHECK (non gérées par le schéma Prisma)
-- ---------------------------------------------------------------------------

ALTER TABLE "faction" ADD CONSTRAINT "faction_alignment_valid" CHECK ("alignment" IN ('FAITHFUL', 'FALLEN'));

ALTER TABLE "warrior" ADD CONSTRAINT "warrior_movement_positive" CHECK ("movement" >= 0);
ALTER TABLE "warrior" ADD CONSTRAINT "warrior_base_size_positive" CHECK ("base_size" > 0);

ALTER TABLE "equipment" ADD CONSTRAINT "equipment_category_valid" CHECK ("category" IN ('RANGED', 'MELEE', 'GRENADE', 'SHIELD', 'ARMOUR', 'EQUIPMENT', 'SPECIAL'));
ALTER TABLE "equipment" ADD CONSTRAINT "equipment_hands_valid" CHECK ("hands" IN (1, 2));
ALTER TABLE "equipment" ADD CONSTRAINT "equipment_not_own_prerequisite" CHECK ("required_equipment_id" <> "id");

ALTER TABLE "warband_list" ADD CONSTRAINT "warband_list_ducats_positive" CHECK ("starting_ducats" >= 0);
ALTER TABLE "warband_list" ADD CONSTRAINT "warband_list_glory_positive" CHECK ("starting_glory" >= 0);
ALTER TABLE "warband_list" ADD CONSTRAINT "warband_list_not_own_base" CHECK ("base_list_id" <> "id");

ALTER TABLE "list_warrior" ADD CONSTRAINT "list_warrior_cost_positive" CHECK ("cost" >= 0);
ALTER TABLE "list_warrior" ADD CONSTRAINT "list_warrior_currency_valid" CHECK ("currency" IN ('DUCAT', 'GLORY'));
ALTER TABLE "list_warrior" ADD CONSTRAINT "list_warrior_min_positive" CHECK ("min_count" >= 0);
ALTER TABLE "list_warrior" ADD CONSTRAINT "list_warrior_max_positive" CHECK ("max_count" >= 1);
ALTER TABLE "list_warrior" ADD CONSTRAINT "list_warrior_count_range" CHECK ("max_count" >= "min_count");

ALTER TABLE "list_equipment" ADD CONSTRAINT "list_equipment_cost_positive" CHECK ("cost" >= 0);
ALTER TABLE "list_equipment" ADD CONSTRAINT "list_equipment_currency_valid" CHECK ("currency" IN ('DUCAT', 'GLORY'));
ALTER TABLE "list_equipment" ADD CONSTRAINT "list_equipment_max_positive" CHECK ("max_per_warband" >= 1);

ALTER TABLE "list_warrior_equipment" ADD CONSTRAINT "list_warrior_equipment_mode_valid" CHECK ("mode" IN ('OPTIONAL', 'REQUIRED', 'INNATE'));
ALTER TABLE "list_warrior_equipment" ADD CONSTRAINT "list_warrior_equipment_max_positive" CHECK ("max_per_warband" >= 1);
ALTER TABLE "list_warrior_equipment" ADD CONSTRAINT "list_warrior_equipment_cost_positive" CHECK ("cost_override" >= 0);

ALTER TABLE "warband" ADD CONSTRAINT "warband_glory_positive" CHECK ("glory_budget" >= 0);

ALTER TABLE "recruit_equipment" ADD CONSTRAINT "recruit_equipment_quantity_positive" CHECK ("quantity" >= 1);
