-- Migration générée par prisma migrate diff à partir de schema.prisma, puis complétée
-- à la main pour suivre le MPD (docs/03-conception/mcd/mpd.sql) :
-- clés entières en GENERATED ALWAYS AS IDENTITY, contraintes UNIQUE et contraintes CHECK.

-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "account" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "email" VARCHAR(255) NOT NULL,
    "username" VARCHAR(50) NOT NULL,
    "password_hash" VARCHAR(255) NOT NULL,
    "role" VARCHAR(20) NOT NULL DEFAULT 'PLAYER',
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "account_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "faction" (
    "id" INTEGER GENERATED ALWAYS AS IDENTITY,
    "name" VARCHAR(100) NOT NULL,
    "description" TEXT,

    CONSTRAINT "faction_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "warrior" (
    "id" INTEGER GENERATED ALWAYS AS IDENTITY,
    "name" VARCHAR(100) NOT NULL,
    "description" TEXT,
    "category" VARCHAR(20) NOT NULL DEFAULT 'INFANTRY',
    "min_availability" SMALLINT NOT NULL DEFAULT 0,
    "max_availability" SMALLINT,
    "movement" SMALLINT NOT NULL DEFAULT 0,
    "melee" SMALLINT NOT NULL DEFAULT 0,
    "ranged" SMALLINT NOT NULL DEFAULT 0,
    "armor" SMALLINT NOT NULL DEFAULT 0,
    "ducat_cost" INTEGER NOT NULL,
    "faction_id" INTEGER NOT NULL,

    CONSTRAINT "warrior_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "equipment" (
    "id" INTEGER GENERATED ALWAYS AS IDENTITY,
    "name" VARCHAR(100) NOT NULL,
    "type" VARCHAR(20) NOT NULL,
    "description" TEXT,
    "ducat_cost" INTEGER NOT NULL,
    "movement_mod" SMALLINT NOT NULL DEFAULT 0,
    "melee_mod" SMALLINT NOT NULL DEFAULT 0,
    "ranged_mod" SMALLINT NOT NULL DEFAULT 0,
    "armor_mod" SMALLINT NOT NULL DEFAULT 0,
    "injury_dice_mod" SMALLINT NOT NULL DEFAULT 0,
    "injury_mod" SMALLINT NOT NULL DEFAULT 0,

    CONSTRAINT "equipment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "special_rule" (
    "id" INTEGER GENERATED ALWAYS AS IDENTITY,
    "name" VARCHAR(100) NOT NULL,
    "description" TEXT,
    "movement_mod" SMALLINT NOT NULL DEFAULT 0,
    "melee_mod" SMALLINT NOT NULL DEFAULT 0,
    "ranged_mod" SMALLINT NOT NULL DEFAULT 0,
    "armor_mod" SMALLINT NOT NULL DEFAULT 0,
    "injury_dice_mod" SMALLINT NOT NULL DEFAULT 0,
    "injury_mod" SMALLINT NOT NULL DEFAULT 0,
    "faction_id" INTEGER,

    CONSTRAINT "special_rule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "warrior_equipment" (
    "warrior_id" INTEGER NOT NULL,
    "equipment_id" INTEGER NOT NULL,

    CONSTRAINT "warrior_equipment_pk" PRIMARY KEY ("warrior_id","equipment_id")
);

-- CreateTable
CREATE TABLE "warband" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" VARCHAR(100) NOT NULL,
    "ducat_budget" INTEGER NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "account_id" UUID NOT NULL,
    "faction_id" INTEGER NOT NULL,

    CONSTRAINT "warband_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "recruit" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "quantity" SMALLINT NOT NULL DEFAULT 1,
    "nickname" VARCHAR(100),
    "warband_id" UUID NOT NULL,
    "warrior_id" INTEGER NOT NULL,

    CONSTRAINT "recruit_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "recruit_equipment" (
    "recruit_id" UUID NOT NULL,
    "equipment_id" INTEGER NOT NULL,

    CONSTRAINT "recruit_equipment_pk" PRIMARY KEY ("recruit_id","equipment_id")
);

-- CreateTable
CREATE TABLE "warband_special_rule" (
    "warband_id" UUID NOT NULL,
    "special_rule_id" INTEGER NOT NULL,

    CONSTRAINT "warband_special_rule_pk" PRIMARY KEY ("warband_id","special_rule_id")
);

-- CreateTable
CREATE TABLE "share_link" (
    "id" INTEGER GENERATED ALWAYS AS IDENTITY,
    "token" VARCHAR(64) NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "warband_id" UUID NOT NULL,

    CONSTRAINT "share_link_pkey" PRIMARY KEY ("id")
);

-- AddUniqueConstraint
ALTER TABLE "account" ADD CONSTRAINT "account_email_unique" UNIQUE ("email");

-- AddUniqueConstraint
ALTER TABLE "account" ADD CONSTRAINT "account_username_unique" UNIQUE ("username");

-- AddUniqueConstraint
ALTER TABLE "faction" ADD CONSTRAINT "faction_name_unique" UNIQUE ("name");

-- CreateIndex
CREATE INDEX "warrior_faction_idx" ON "warrior"("faction_id");

-- AddUniqueConstraint
ALTER TABLE "warrior" ADD CONSTRAINT "warrior_name_unique" UNIQUE ("faction_id", "name");

-- AddUniqueConstraint
ALTER TABLE "equipment" ADD CONSTRAINT "equipment_name_unique" UNIQUE ("name");

-- AddUniqueConstraint
ALTER TABLE "special_rule" ADD CONSTRAINT "special_rule_name_unique" UNIQUE ("name");

-- CreateIndex
CREATE INDEX "special_rule_faction_idx" ON "special_rule"("faction_id");

-- CreateIndex
CREATE INDEX "warrior_equipment_equip_idx" ON "warrior_equipment"("equipment_id");

-- CreateIndex
CREATE INDEX "warband_account_idx" ON "warband"("account_id");

-- CreateIndex
CREATE INDEX "recruit_warband_idx" ON "recruit"("warband_id");

-- CreateIndex
CREATE INDEX "recruit_equipment_equip_idx" ON "recruit_equipment"("equipment_id");

-- AddUniqueConstraint
ALTER TABLE "share_link" ADD CONSTRAINT "share_link_token_unique" UNIQUE ("token");

-- CreateIndex
CREATE INDEX "share_link_warband_idx" ON "share_link"("warband_id");

-- AddForeignKey
ALTER TABLE "warrior" ADD CONSTRAINT "warrior_faction_fk" FOREIGN KEY ("faction_id") REFERENCES "faction"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "special_rule" ADD CONSTRAINT "special_rule_faction_fk" FOREIGN KEY ("faction_id") REFERENCES "faction"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "warrior_equipment" ADD CONSTRAINT "warrior_equipment_warrior_fk" FOREIGN KEY ("warrior_id") REFERENCES "warrior"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "warrior_equipment" ADD CONSTRAINT "warrior_equipment_equipment_fk" FOREIGN KEY ("equipment_id") REFERENCES "equipment"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "warband" ADD CONSTRAINT "warband_account_fk" FOREIGN KEY ("account_id") REFERENCES "account"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "warband" ADD CONSTRAINT "warband_faction_fk" FOREIGN KEY ("faction_id") REFERENCES "faction"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "recruit" ADD CONSTRAINT "recruit_warband_fk" FOREIGN KEY ("warband_id") REFERENCES "warband"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "recruit" ADD CONSTRAINT "recruit_warrior_fk" FOREIGN KEY ("warrior_id") REFERENCES "warrior"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "recruit_equipment" ADD CONSTRAINT "recruit_equipment_recruit_fk" FOREIGN KEY ("recruit_id") REFERENCES "recruit"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "recruit_equipment" ADD CONSTRAINT "recruit_equipment_equipment_fk" FOREIGN KEY ("equipment_id") REFERENCES "equipment"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "warband_special_rule" ADD CONSTRAINT "warband_special_rule_warband_fk" FOREIGN KEY ("warband_id") REFERENCES "warband"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "warband_special_rule" ADD CONSTRAINT "warband_special_rule_rule_fk" FOREIGN KEY ("special_rule_id") REFERENCES "special_rule"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "share_link" ADD CONSTRAINT "share_link_warband_fk" FOREIGN KEY ("warband_id") REFERENCES "warband"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- ---------------------------------------------------------------------------
-- Contraintes CHECK (non gérées par le schéma Prisma)
-- ---------------------------------------------------------------------------

ALTER TABLE "account" ADD CONSTRAINT "account_role_valid" CHECK ("role" IN ('PLAYER', 'ADMIN'));

ALTER TABLE "warrior" ADD CONSTRAINT "warrior_cost_positive" CHECK ("ducat_cost" >= 0);
ALTER TABLE "warrior" ADD CONSTRAINT "warrior_category_valid" CHECK ("category" IN ('LEADER', 'ELITE', 'INFANTRY'));
ALTER TABLE "warrior" ADD CONSTRAINT "warrior_min_availability_positive" CHECK ("min_availability" >= 0);
ALTER TABLE "warrior" ADD CONSTRAINT "warrior_max_availability_positive" CHECK ("max_availability" >= 1);
ALTER TABLE "warrior" ADD CONSTRAINT "warrior_availability_range" CHECK ("max_availability" >= "min_availability");

ALTER TABLE "equipment" ADD CONSTRAINT "equipment_type_valid" CHECK ("type" IN ('MELEE', 'RANGED', 'ARMOR', 'ACCESSORY'));
ALTER TABLE "equipment" ADD CONSTRAINT "equipment_cost_positive" CHECK ("ducat_cost" >= 0);

ALTER TABLE "warband" ADD CONSTRAINT "warband_budget_positive" CHECK ("ducat_budget" > 0);

ALTER TABLE "recruit" ADD CONSTRAINT "recruit_quantity_positive" CHECK ("quantity" >= 1);

ALTER TABLE "share_link" ADD CONSTRAINT "share_link_expiration_valid" CHECK ("expires_at" > "created_at");
