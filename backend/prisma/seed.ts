// Jeu de données de test (FR-102).
// Lancé par `npm run db:seed -w backend`, ou par `npm run db:reset -w backend`
// qui recrée la base puis la remplit. Le script est rejouable : chaque ligne
// est créée ou mise à jour d'après sa clé naturelle, sans doublon.

import { PrismaPg } from '@prisma/adapter-pg';
import bcrypt from 'bcryptjs';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { equipment, faction, lists, warriors } from './seed-data/trench-pilgrims.js';

const BCRYPT_ROUNDS = 12;

const connectionString = process.env.DATABASE_URL;
if (!connectionString) {
  throw new Error('DATABASE_URL est absente.');
}

const prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString }) });

type TestAccount = { role: 'PLAYER' | 'ADMIN'; prefix: string };

const testAccounts: TestAccount[] = [
  { role: 'PLAYER', prefix: 'SEED_PLAYER' },
  { role: 'ADMIN', prefix: 'SEED_ADMIN' },
];

async function seedAccounts() {
  for (const { role, prefix } of testAccounts) {
    const email = process.env[`${prefix}_EMAIL`];
    const username = process.env[`${prefix}_USERNAME`];
    const password = process.env[`${prefix}_PASSWORD`];

    if (!email || !username || !password) {
      console.warn(`Compte ${role} ignoré : variables ${prefix}_* absentes du .env.`);
      continue;
    }

    const passwordHash = await bcrypt.hash(password, BCRYPT_ROUNDS);
    await prisma.account.upsert({
      where: { email },
      update: { username, passwordHash, role },
      create: { email, username, passwordHash, role },
    });
    console.log(`Compte ${role} : ${email}`);
  }
}

// 'BLAST:3"' devient { name: 'BLAST', value: '3"' }
function parseKeyword(ref: string) {
  const [name, value] = ref.split(':');
  return { name, value: value ?? null };
}

const keywordIds = new Map<string, number>();

async function keywordId(name: string) {
  let id = keywordIds.get(name);
  if (id === undefined) {
    ({ id } = await prisma.keyword.upsert({ where: { name }, update: {}, create: { name } }));
    keywordIds.set(name, id);
  }
  return id;
}

function lookup<T>(map: Map<string, T>, name: string, kind: string): T {
  const value = map.get(name);
  if (value === undefined) {
    throw new Error(`${kind} inconnu : ${name}`);
  }
  return value;
}

async function seedEquipment() {
  const ids = new Map<string, number>();
  const prerequisites: [string, string][] = [];

  for (const { keywords = [], requires, ...item } of equipment) {
    const { id } = await prisma.equipment.upsert({ where: { name: item.name }, update: item, create: item });
    ids.set(item.name, id);
    if (requires) {
      prerequisites.push([item.name, requires]);
    }

    for (const ref of keywords) {
      const { name, value } = parseKeyword(ref);
      const kwId = await keywordId(name);
      await prisma.equipmentKeyword.upsert({
        where: { equipmentId_keywordId: { equipmentId: id, keywordId: kwId } },
        update: { value },
        create: { equipmentId: id, keywordId: kwId, value },
      });
    }
  }

  // Prérequis, une fois tous les équipements créés
  for (const [name, required] of prerequisites) {
    await prisma.equipment.update({
      where: { name },
      data: { requiredEquipmentId: lookup(ids, required, 'Équipement') },
    });
  }

  return ids;
}

async function seedWarriors(factionId: number) {
  const ids = new Map<string, number>();

  for (const { keywords, abilities, ...warrior } of warriors) {
    const { id } = await prisma.warrior.upsert({
      where: { factionId_name: { factionId, name: warrior.name } },
      update: warrior,
      create: { ...warrior, factionId },
    });
    ids.set(warrior.name, id);

    for (const ref of keywords) {
      const { name, value } = parseKeyword(ref);
      const kwId = await keywordId(name);
      await prisma.warriorKeyword.upsert({
        where: { warriorId_keywordId: { warriorId: id, keywordId: kwId } },
        update: { value },
        create: { warriorId: id, keywordId: kwId, value },
      });
    }

    for (const name of abilities) {
      await prisma.warriorAbility.upsert({
        where: { warriorId_name: { warriorId: id, name } },
        update: {},
        create: { warriorId: id, name },
      });
    }
  }

  return ids;
}

async function seedLists(factionId: number, equipmentIds: Map<string, number>, warriorIds: Map<string, number>) {
  const listIds = new Map<string, number>();

  for (const list of lists) {
    const baseListId = list.baseList ? lookup(listIds, list.baseList, 'Liste') : null;
    const { id: warbandListId } = await prisma.warbandList.upsert({
      where: { name: list.name },
      update: { factionId, baseListId },
      create: { name: list.name, factionId, baseListId },
    });
    listIds.set(list.name, warbandListId);

    for (const name of list.rules) {
      await prisma.listRule.upsert({
        where: { warbandListId_name: { warbandListId, name } },
        update: {},
        create: { warbandListId, name },
      });
    }

    const armouryIds = new Map<string, number>();
    for (const { item, ...entry } of list.armoury) {
      const equipmentId = lookup(equipmentIds, item, 'Équipement');
      const data = { cost: entry.cost, currency: entry.currency ?? 'DUCAT', maxPerWarband: entry.maxPerWarband ?? null };
      const { id } = await prisma.listEquipment.upsert({
        where: { warbandListId_equipmentId: { warbandListId, equipmentId } },
        update: data,
        create: { ...data, warbandListId, equipmentId },
      });
      armouryIds.set(item, id);
    }

    for (const { warrior, equipment: allowed, abilities = [], ...entry } of list.warriors) {
      const warriorId = lookup(warriorIds, warrior, 'Combattant');
      const data = {
        cost: entry.cost,
        currency: entry.currency ?? 'DUCAT',
        minCount: entry.minCount,
        maxCount: entry.maxCount,
        rangedOverride: entry.rangedOverride ?? null,
      };
      const { id: listWarriorId } = await prisma.listWarrior.upsert({
        where: { warbandListId_warriorId: { warbandListId, warriorId } },
        update: data,
        create: { ...data, warbandListId, warriorId },
      });

      // Pas de clé naturelle pour une ligne de retrait : on remplace les capacités de l'entrée
      await prisma.listWarriorAbility.deleteMany({ where: { listWarriorId } });
      for (const { name, replaces } of abilities) {
        const replaced = replaces
          ? await prisma.warriorAbility.findUniqueOrThrow({ where: { warriorId_name: { warriorId, name: replaces } } })
          : null;
        await prisma.listWarriorAbility.create({ data: { listWarriorId, name: name ?? null, replacedAbilityId: replaced?.id ?? null } });
      }

      for (const { item, ...link } of allowed) {
        const listEquipmentId = lookup(armouryIds, item, `Équipement de ${list.name}`);
        const linkData = {
          mode: link.mode ?? 'OPTIONAL',
          maxPerWarband: link.maxPerWarband ?? null,
          costOverride: link.costOverride ?? null,
        };
        await prisma.listWarriorEquipment.upsert({
          where: { listWarriorId_listEquipmentId: { listWarriorId, listEquipmentId } },
          update: linkData,
          create: { ...linkData, listWarriorId, listEquipmentId },
        });
      }
    }

    console.log(`Liste ${list.name} : ${list.warriors.length} combattants, ${list.armoury.length} équipements`);
  }
}

async function seedCatalog() {
  const { id: factionId } = await prisma.faction.upsert({
    where: { name: faction.name },
    update: { alignment: faction.alignment },
    create: faction,
  });

  const equipmentIds = await seedEquipment();
  const warriorIds = await seedWarriors(factionId);
  await seedLists(factionId, equipmentIds, warriorIds);
}

try {
  await seedAccounts();
  await seedCatalog();
} finally {
  await prisma.$disconnect();
}
