-- Capacités propres à une liste : ajout, remplacement ou retrait d'une capacité
-- du profil pour un combattant de la liste (FR-102).
-- Migration générée par prisma migrate diff à partir de schema.prisma, puis complétée
-- à la main pour suivre le MPD (docs/03-conception/mcd/mpd.sql) :
-- clé entière en GENERATED ALWAYS AS IDENTITY, contraintes UNIQUE et contrainte CHECK.

-- CreateTable
CREATE TABLE "list_warrior_ability" (
    "id" INTEGER GENERATED ALWAYS AS IDENTITY,
    "name" VARCHAR(100),
    "description" TEXT,
    "list_warrior_id" INTEGER NOT NULL,
    "replaced_ability_id" INTEGER,

    CONSTRAINT "list_warrior_ability_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "list_warrior_ability_replaced_idx" ON "list_warrior_ability"("replaced_ability_id");

-- AddUnique
ALTER TABLE "list_warrior_ability" ADD CONSTRAINT "list_warrior_ability_name_unique" UNIQUE ("list_warrior_id", "name");

-- AddUnique
ALTER TABLE "list_warrior_ability" ADD CONSTRAINT "list_warrior_ability_replaced_unique" UNIQUE ("list_warrior_id", "replaced_ability_id");

-- AddForeignKey
ALTER TABLE "list_warrior_ability" ADD CONSTRAINT "list_warrior_ability_warrior_fk" FOREIGN KEY ("list_warrior_id") REFERENCES "list_warrior"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "list_warrior_ability" ADD CONSTRAINT "list_warrior_ability_replaced_fk" FOREIGN KEY ("replaced_ability_id") REFERENCES "warrior_ability"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- Une ligne ajoute une capacité (name), en remplace une (name et replaced_ability_id)
-- ou en retire une (replaced_ability_id seul) : elle n'est jamais vide.
ALTER TABLE "list_warrior_ability" ADD CONSTRAINT "list_warrior_ability_not_empty" CHECK ("name" IS NOT NULL OR "replaced_ability_id" IS NOT NULL);
