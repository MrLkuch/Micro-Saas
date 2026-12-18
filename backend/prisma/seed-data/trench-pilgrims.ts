// Catalogue Trench Pilgrims pour le jeu de données de test.
// Sources : Trench Pilgrims Compendium (v1.1) pour les combattants, l'armurerie
// et les variantes ; Trench Crusade Digital Rulebook (Battlekit) pour les profils
// des armes et équipements ordinaires.
// Seuls les noms et les valeurs chiffrées sont repris, pas les textes des règles.

export type Currency = 'DUCAT' | 'GLORY';

// Mot-clé, avec son paramètre éventuel après deux-points : 'BLAST:3"', 'REGENERATE:1'
type KeywordRef = string;

export type SeedEquipment = {
  name: string;
  category: 'RANGED' | 'MELEE' | 'GRENADE' | 'SHIELD' | 'ARMOUR' | 'EQUIPMENT' | 'SPECIAL';
  hands?: 1 | 2;
  range?: string;
  diceMod?: number;
  injuryDiceMod?: number;
  injuryMod?: number;
  rangedMod?: number;
  armorMod?: number;
  isHeadgear?: boolean;
  shieldCombo?: boolean;
  hasBayonetLug?: boolean;
  needsBayonetLug?: boolean;
  requires?: string;
  keywords?: KeywordRef[];
};

export type SeedWarrior = {
  name: string;
  movement: number;
  ranged: number | null;
  melee: number | null;
  armor: number;
  baseSize: number;
  keywords: KeywordRef[];
  abilities: string[];
};

export type SeedArmouryEntry = {
  item: string;
  cost: number;
  currency?: Currency;
  maxPerWarband?: number;
};

export type SeedWarriorEquipment = {
  item: string;
  mode?: 'OPTIONAL' | 'REQUIRED' | 'INNATE';
  maxPerWarband?: number;
  costOverride?: number;
};

// Capacité propre à la liste : name seul ajoute, name et replaces remplace, replaces seul retire
export type SeedListAbility = { name?: string; replaces?: string };

export type SeedListWarrior = {
  warrior: string;
  cost: number;
  currency?: Currency;
  minCount: number;
  maxCount: number | null;
  rangedOverride?: number;
  abilities?: SeedListAbility[];
  equipment: SeedWarriorEquipment[];
};

export type SeedList = {
  name: string;
  baseList?: string;
  rules: string[];
  armoury: SeedArmouryEntry[];
  warriors: SeedListWarrior[];
};

export const faction = { name: 'Trench Pilgrims', alignment: 'FAITHFUL' as const };

// ---------------------------------------------------------------------------
// Équipements
// ---------------------------------------------------------------------------

export const equipment: SeedEquipment[] = [
  // Armes de tir
  { name: 'Automatic Pistol', category: 'RANGED', hands: 1, range: '12"/Melee', keywords: ['ASSAULT', 'AUTOMATIC:2', 'PISTOL'] },
  { name: 'Blunderbuss', category: 'RANGED', hands: 2, range: '10"', shieldCombo: true, keywords: ['SHRAPNEL'] },
  { name: 'Bolt-Action Rifle', category: 'RANGED', hands: 2, range: '24"', hasBayonetLug: true },
  { name: 'Flamethrower', category: 'RANGED', hands: 2, range: '8"', injuryDiceMod: -1, keywords: ['FIRE', 'FLAMETHROWER', 'IGNORE ARMOUR'] },
  { name: 'Machine Gun', category: 'RANGED', hands: 2, range: '36"', keywords: ['AUTOMATIC:3', 'HEAVY', 'RELOAD'] },
  { name: 'Musket', category: 'RANGED', hands: 2, range: '18"', injuryDiceMod: -1, hasBayonetLug: true },
  { name: 'Pistol', category: 'RANGED', hands: 1, range: '12"/Melee', keywords: ['PISTOL'] },
  { name: 'Punt Gun', category: 'RANGED', hands: 2, range: '18"', diceMod: 1, injuryDiceMod: 1, keywords: ['HEAVY', 'SHOTGUN', 'SHRAPNEL'] },
  { name: 'Semi-Automatic Rifle', category: 'RANGED', hands: 2, range: '24"', hasBayonetLug: true, keywords: ['ASSAULT'] },
  { name: 'Shotgun', category: 'RANGED', hands: 2, range: '12"', diceMod: 1, hasBayonetLug: true, shieldCombo: true, keywords: ['SHOTGUN'] },
  { name: 'Sniper Rifle', category: 'RANGED', hands: 2, range: '48"', diceMod: 1, keywords: ['CRITICAL', 'RISKY'] },
  { name: 'Submachine Gun', category: 'RANGED', hands: 2, range: '16"', hasBayonetLug: true, shieldCombo: true, keywords: ['ASSAULT'] },
  { name: 'Automatic Rifle', category: 'RANGED', hands: 2, range: '24"', hasBayonetLug: true, keywords: ['ASSAULT', 'AUTOMATIC:2'] },
  { name: 'Anti-Materiel Rifle', category: 'RANGED', hands: 2, range: '36"', injuryDiceMod: 1, keywords: ['CRITICAL', 'HEAVY', 'IGNORE ARMOUR'] },
  { name: 'Autocannon', category: 'RANGED', hands: 2, range: '48"', injuryDiceMod: 1, keywords: ['AUTOMATIC:3', 'HEAVY', 'INNATE'] },
  { name: 'Gas Censer', category: 'RANGED', hands: 2, range: '6"', keywords: ['GAS', 'IGNORE ARMOUR', 'INNATE', 'RELOAD'] },
  { name: 'Heavy Flamethrower', category: 'RANGED', hands: 2, range: '10"', injuryDiceMod: -1, keywords: ['AUTOMATIC:2', 'FIRE', 'FLAMETHROWER', 'HEAVY', 'IGNORE ARMOUR'] },
  { name: 'Trench Mortar', category: 'RANGED', hands: 2, range: '6"-36"', injuryDiceMod: 1, keywords: ['BLAST:3"', 'FIRE', 'HEAVY', 'IGNORE COVER', 'INNATE', 'SCATTER'] },

  // Armes de corps à corps
  { name: 'Anti-Tank Hammer', category: 'MELEE', hands: 2, range: 'Melee', injuryDiceMod: 1, keywords: ['CRITICAL', 'IGNORE ARMOUR', 'RISKY'] },
  { name: 'Bayonet', category: 'MELEE', hands: 2, range: 'Melee', shieldCombo: true, needsBayonetLug: true, keywords: ['CUMBERSOME'] },
  { name: 'Flail/Scourge', category: 'MELEE', hands: 1, range: 'Melee', diceMod: 1 },
  { name: 'Great Flail/Scourge', category: 'MELEE', hands: 2, range: 'Melee', diceMod: 1, injuryDiceMod: 1, keywords: ['CUMBERSOME', 'HEAVY'] },
  { name: 'Great Hammer/Maul', category: 'MELEE', hands: 2, range: 'Melee', injuryMod: 1, keywords: ['HEAVY'] },
  { name: 'Great Sword/Axe', category: 'MELEE', hands: 2, range: 'Melee', injuryDiceMod: 1, keywords: ['CRITICAL', 'HEAVY'] },
  { name: 'Misericordia', category: 'MELEE', hands: 1, range: 'Melee' },
  { name: 'Polearm', category: 'MELEE', hands: 2, range: 'Melee', shieldCombo: true, keywords: ['BLOCK', 'CUMBERSOME'] },
  { name: 'Sword/Axe', category: 'MELEE', hands: 1, range: 'Melee', keywords: ['CRITICAL'] },
  { name: 'Trench Club', category: 'MELEE', hands: 1, range: 'Melee' },
  { name: 'Trench Knife', category: 'MELEE', hands: 1, range: 'Melee', diceMod: -1 },
  { name: 'Bonebreaker Mace', category: 'MELEE', hands: 1, range: 'Melee', injuryDiceMod: 1, keywords: ['INNATE', 'RISKY'] },
  { name: 'Catherine Wheel', category: 'MELEE', hands: 1, range: 'Melee', diceMod: 1, keywords: ['DEADLY', 'HEAVY', 'INNATE', 'RISKY'] },

  // Grenades
  { name: 'Incendiary Grenades', category: 'GRENADE', range: '8"', keywords: ['ASSAULT', 'FIRE', 'FUMBLE', 'IGNORE COVER', 'IGNORE LONG RANGE'] },
  { name: 'Molotov Cocktail', category: 'GRENADE', range: '6"', injuryDiceMod: -1, keywords: ['ASSAULT', 'FIRE', 'FUMBLE', 'IGNORE COVER', 'IGNORE LONG RANGE'] },
  { name: 'Warcross', category: 'GRENADE', range: '8"', keywords: ['ASSAULT', 'IGNORE LONG RANGE'] },

  // Boucliers et armures
  { name: 'Holy Icon Shield', category: 'SHIELD', injuryMod: -1, shieldCombo: true, keywords: ['IMPERVIOUS'] },
  { name: 'Trench Shield', category: 'SHIELD', injuryMod: -1, shieldCombo: true },
  { name: 'Reinforced Armour', category: 'ARMOUR', injuryMod: -2 },
  { name: 'Standard Armour', category: 'ARMOUR', injuryMod: -1 },

  // Matériel
  { name: 'Blessed Icon', category: 'EQUIPMENT', keywords: ['CONSUMABLE'] },
  { name: 'Field Shrine', category: 'EQUIPMENT', keywords: ['DEPLOYABLE'] },
  { name: 'Gas Mask', category: 'EQUIPMENT', keywords: ['NEGATE GAS'] },
  { name: 'Holy Relic', category: 'EQUIPMENT', keywords: ['BLESSED:1'] },
  { name: 'Incendiary Ammunition', category: 'EQUIPMENT', keywords: ['AMMUNITION:FIRE', 'CONSUMABLE'] },
  { name: 'Iron Capirote', category: 'EQUIPMENT', isHeadgear: true, keywords: ['NEGATE FEAR', 'NEGATE SHRAPNEL'] },
  { name: 'Martyrdom Pills', category: 'EQUIPMENT', keywords: ['CONSUMABLE'] },
  { name: 'Medi-kit', category: 'EQUIPMENT' },
  { name: 'Mountaineer Kit', category: 'EQUIPMENT' },
  { name: 'Musical Instrument', category: 'EQUIPMENT', keywords: ['HELD'] },
  { name: 'Troop Flag', category: 'EQUIPMENT', keywords: ['LEADER', 'HELD'] },
  { name: 'Communicant Cross', category: 'EQUIPMENT', isHeadgear: true, keywords: ['INNATE', 'NEGATE FEAR', 'NEGATE GAS', 'NEGATE SHRAPNEL'] },
  { name: 'Martyrdom Device', category: 'EQUIPMENT', keywords: ['BLAST:3"', 'CONSUMABLE', 'SHRAPNEL'] },
  { name: 'Minenhelm', category: 'EQUIPMENT', requires: 'Martyrdom Device', keywords: ['INNATE'] },
  { name: 'Hyssop Weave', category: 'EQUIPMENT' },
  { name: 'Sacrificial Lamb', category: 'EQUIPMENT', keywords: ['CONSUMABLE'] },
  { name: 'Gas Filters', category: 'EQUIPMENT', keywords: ['INNATE', 'NEGATE GAS'] },

  // Spécial : options achetées sur un combattant et équipements propres au Sanctuaire d'anachorète
  { name: 'Zealot Strength', category: 'SPECIAL', keywords: ['STRONG'] },
  { name: 'Grand Anchorite', category: 'SPECIAL', keywords: ['INNATE'] },
  { name: 'Hallowed Anchorite', category: 'SPECIAL', keywords: ['INNATE'] },
  { name: 'Holy Diesel Engine', category: 'SPECIAL', keywords: ['INNATE'] },
  { name: 'Piston Legs', category: 'SPECIAL', keywords: ['INNATE'] },
  { name: 'Sacred Geometry', category: 'SPECIAL', rangedMod: 1, keywords: ['INNATE'] },
  { name: 'Wrathful Cherub Face', category: 'SPECIAL', keywords: ['INNATE'] },
];

// ---------------------------------------------------------------------------
// Combattants
// ---------------------------------------------------------------------------

export const warriors: SeedWarrior[] = [
  { name: 'War Prophet', movement: 6, ranged: 2, melee: 2, armor: 0, baseSize: 32, keywords: ['PILGRIM', 'ELITE', 'LEADER'], abilities: ['Laying on of Hands', 'Loudspeakers', 'Memento Mori'] },
  { name: 'Communicant', movement: 6, ranged: -3, melee: 2, armor: 0, baseSize: 40, keywords: ['PILGRIM', 'ELITE', 'LIMITED POTENTIAL', 'REGENERATE:1', 'STRONG', 'TOUGH'], abilities: ['Bodyguard'] },
  { name: 'Castigator', movement: 6, ranged: 1, melee: 1, armor: 0, baseSize: 32, keywords: ['PILGRIM', 'ELITE'], abilities: ['Enforced Orthodoxy', 'Path of Righteousness', 'Whip of God'] },
  { name: 'Trench Pilgrim', movement: 6, ranged: 0, melee: 0, armor: 0, baseSize: 25, keywords: ['PILGRIM'], abilities: ['Resurrection'] },
  { name: 'Stigmatic Nun', movement: 8, ranged: 1, melee: 1, armor: 0, baseSize: 25, keywords: ['PILGRIM', 'REGENERATE:1'], abilities: ['Agile', 'Blessed Stigmata'] },
  { name: 'Ecclesiastic Prisoner', movement: 6, ranged: null, melee: -1, armor: 0, baseSize: 25, keywords: ['PILGRIM', 'UNPROMOTABLE'], abilities: ['Awaited', 'Feeble Flailing', 'Mad Dash'] },
  { name: 'Anchorite Shrine', movement: 6, ranged: null, melee: 2, armor: -3, baseSize: 60, keywords: ['PILGRIM', 'FEAR', 'NEGATE SHRAPNEL', 'STRONG', 'TOUGH', 'UNPROMOTABLE'], abilities: ['Broken on the Wheel'] },
];

// ---------------------------------------------------------------------------
// Liste de base
// ---------------------------------------------------------------------------

const baseArmoury: SeedArmouryEntry[] = [
  { item: 'Automatic Pistol', cost: 20, maxPerWarband: 2 },
  { item: 'Blunderbuss', cost: 5 },
  { item: 'Bolt-Action Rifle', cost: 10 },
  { item: 'Flamethrower', cost: 30, maxPerWarband: 2 },
  { item: 'Machine Gun', cost: 2, currency: 'GLORY' },
  { item: 'Musket', cost: 5 },
  { item: 'Pistol', cost: 6 },
  { item: 'Punt Gun', cost: 20, maxPerWarband: 2 },
  { item: 'Semi-Automatic Rifle', cost: 15 },
  { item: 'Shotgun', cost: 10 },
  { item: 'Sniper Rifle', cost: 2, currency: 'GLORY' },
  { item: 'Submachine Gun', cost: 2, currency: 'GLORY' },
  { item: 'Anti-Tank Hammer', cost: 35, maxPerWarband: 3 },
  { item: 'Bayonet', cost: 2 },
  { item: 'Flail/Scourge', cost: 5 },
  { item: 'Great Flail/Scourge', cost: 15, maxPerWarband: 1 },
  { item: 'Great Hammer/Maul', cost: 10 },
  { item: 'Great Sword/Axe', cost: 12 },
  { item: 'Misericordia', cost: 15, maxPerWarband: 1 },
  { item: 'Polearm', cost: 7 },
  { item: 'Sword/Axe', cost: 4 },
  { item: 'Trench Club', cost: 3 },
  { item: 'Trench Knife', cost: 1 },
  { item: 'Incendiary Grenades', cost: 10 },
  { item: 'Molotov Cocktail', cost: 5 },
  { item: 'Warcross', cost: 5 },
  { item: 'Holy Icon Shield', cost: 2, currency: 'GLORY' },
  { item: 'Trench Shield', cost: 10 },
  { item: 'Reinforced Armour', cost: 40 },
  { item: 'Standard Armour', cost: 15 },
  { item: 'Blessed Icon', cost: 15 },
  { item: 'Field Shrine', cost: 2, currency: 'GLORY' },
  { item: 'Gas Mask', cost: 5 },
  { item: 'Holy Relic', cost: 2, currency: 'GLORY' },
  { item: 'Incendiary Ammunition', cost: 15, maxPerWarband: 1 },
  { item: 'Iron Capirote', cost: 7 },
  { item: 'Martyrdom Pills', cost: 20, maxPerWarband: 3 },
  { item: 'Medi-kit', cost: 5 },
  { item: 'Mountaineer Kit', cost: 3, maxPerWarband: 1 },
  { item: 'Musical Instrument', cost: 15, maxPerWarband: 1 },
  { item: 'Troop Flag', cost: 1, currency: 'GLORY', maxPerWarband: 1 },
  // Hors des tables d'armurerie, propres à certains combattants
  { item: 'Communicant Cross', cost: 0 },
  { item: 'Martyrdom Device', cost: 25 },
  { item: 'Minenhelm', cost: 10 },
  { item: 'Bonebreaker Mace', cost: 0 },
  { item: 'Catherine Wheel', cost: 0 },
  { item: 'Zealot Strength', cost: 5 },
];

// Tables d'armurerie ordinaires, sans les objets propres à un combattant
const armouryTables = baseArmoury
  .map((entry) => entry.item)
  .filter((item) => !['Communicant Cross', 'Martyrdom Device', 'Minenhelm', 'Bonebreaker Mace', 'Catherine Wheel', 'Zealot Strength'].includes(item));

const eliteOnly = ['Anti-Tank Hammer', 'Holy Icon Shield', 'Reinforced Armour', 'Holy Relic'];

const rangedAndGrenades = new Set(
  equipment.filter((e) => e.category === 'RANGED' || e.category === 'GRENADE').map((e) => e.name),
);

const optional = (items: string[]): SeedWarriorEquipment[] => items.map((item) => ({ item }));

const eliteKit = optional(armouryTables);
const troopKit = optional(armouryTables.filter((item) => !eliteOnly.includes(item)));
const nunKit = optional(
  armouryTables.filter(
    (item) => !eliteOnly.includes(item) && (!rangedAndGrenades.has(item) || ['Automatic Pistol', 'Pistol', 'Warcross'].includes(item)),
  ),
);

const trenchPilgrims: SeedList = {
  name: 'Trench Pilgrims',
  rules: [],
  armoury: baseArmoury,
  warriors: [
    { warrior: 'War Prophet', cost: 90, minCount: 1, maxCount: 1, equipment: eliteKit },
    { warrior: 'Communicant', cost: 100, minCount: 0, maxCount: 1, equipment: [...eliteKit, { item: 'Communicant Cross', mode: 'INNATE' }] },
    { warrior: 'Castigator', cost: 50, minCount: 0, maxCount: 1, equipment: [...eliteKit, { item: 'Zealot Strength' }] },
    { warrior: 'Trench Pilgrim', cost: 30, minCount: 0, maxCount: null, equipment: [...troopKit, { item: 'Zealot Strength', maxPerWarband: 1 }] },
    { warrior: 'Stigmatic Nun', cost: 60, minCount: 0, maxCount: 4, equipment: nunKit },
    {
      warrior: 'Ecclesiastic Prisoner',
      cost: 20,
      minCount: 0,
      maxCount: null,
      equipment: [{ item: 'Martyrdom Device', maxPerWarband: 4 }, { item: 'Minenhelm' }],
    },
    {
      warrior: 'Anchorite Shrine',
      cost: 140,
      minCount: 0,
      maxCount: 1,
      equipment: [
        { item: 'Bonebreaker Mace', mode: 'INNATE' },
        { item: 'Catherine Wheel', mode: 'INNATE' },
      ],
    },
  ],
};

// ---------------------------------------------------------------------------
// Variantes
// ---------------------------------------------------------------------------

const withEntry = (list: SeedListWarrior[], name: string, change: Partial<SeedListWarrior>) =>
  list.map((entry) => (entry.warrior === name ? { ...entry, ...change } : entry));

const addEquipment = (list: SeedListWarrior[], names: string[], items: SeedWarriorEquipment[]) =>
  list.map((entry) => (names.includes(entry.warrior) ? { ...entry, equipment: [...entry.equipment, ...items] } : entry));

let cavalcadeWarriors = withEntry(trenchPilgrims.warriors, 'Communicant', { cost: 5, currency: 'GLORY' });
cavalcadeWarriors = withEntry(cavalcadeWarriors, 'Ecclesiastic Prisoner', { maxCount: 2 });
// Day of His Wrath : le War Prophet échange Laying on of Hands contre Day of His Wrath
cavalcadeWarriors = withEntry(cavalcadeWarriors, 'War Prophet', { abilities: [{ name: 'Day of His Wrath', replaces: 'Laying on of Hands' }] });
cavalcadeWarriors = addEquipment(cavalcadeWarriors, ['War Prophet', 'Communicant', 'Castigator', 'Stigmatic Nun'], [{ item: 'Hyssop Weave' }]);
cavalcadeWarriors = addEquipment(
  cavalcadeWarriors,
  ['War Prophet', 'Communicant', 'Castigator', 'Trench Pilgrim', 'Stigmatic Nun', 'Anchorite Shrine'],
  [{ item: 'Sacrificial Lamb' }],
);
// Blood of the Lamb : une Nonne au plus peut recevoir STRONG
cavalcadeWarriors = addEquipment(cavalcadeWarriors, ['Stigmatic Nun'], [{ item: 'Zealot Strength', maxPerWarband: 1 }]);

const cavalcade: SeedList = {
  name: 'Cavalcade of the Tenth Plague',
  baseList: 'Trench Pilgrims',
  rules: ['Blood of the Lamb', 'Day of His Wrath', 'Favour of the Lord', 'Heaven Awaits', 'Only the Righteous', 'Stolen Communicants', 'The Unclean'],
  armoury: [...baseArmoury, { item: 'Hyssop Weave', cost: 10, maxPerWarband: 3 }, { item: 'Sacrificial Lamb', cost: 5 }],
  warriors: cavalcadeWarriors,
};

const methodiusRanged = ['Automatic Rifle', 'Machine Gun', 'Submachine Gun'];
const anchoriteRanged: SeedWarriorEquipment[] = [
  { item: 'Anti-Materiel Rifle' },
  { item: 'Autocannon' },
  { item: 'Gas Censer' },
  { item: 'Heavy Flamethrower' },
  { item: 'Punt Gun', costOverride: 10 },
  { item: 'Trench Mortar' },
];
const anchoriteBattlekit = optional(['Gas Filters', 'Grand Anchorite', 'Hallowed Anchorite', 'Holy Diesel Engine', 'Piston Legs', 'Sacred Geometry', 'Wrathful Cherub Face']);

let methodiusWarriors = trenchPilgrims.warriors.filter((entry) => entry.warrior !== 'Communicant');
methodiusWarriors = addEquipment(methodiusWarriors, ['War Prophet', 'Castigator', 'Trench Pilgrim'], optional(['Automatic Rifle']));
methodiusWarriors = methodiusWarriors.map((entry) =>
  entry.warrior === 'Stigmatic Nun'
    ? {
        ...entry,
        maxCount: 3,
        equipment: entry.equipment.map((e) => (e.item === 'Standard Armour' ? { ...e, mode: 'REQUIRED' as const } : e)),
      }
    : entry,
);
methodiusWarriors = withEntry(methodiusWarriors, 'Ecclesiastic Prisoner', { equipment: [] });
methodiusWarriors = withEntry(methodiusWarriors, 'Anchorite Shrine', {
  maxCount: 2,
  rangedOverride: 0,
  // Mortal Sin : aucun combattant ne peut être Broken on the Wheel
  abilities: [{ replaces: 'Broken on the Wheel' }],
  equipment: [...trenchPilgrims.warriors.find((e) => e.warrior === 'Anchorite Shrine')!.equipment, ...anchoriteRanged, ...anchoriteBattlekit],
});

const methodius: SeedList = {
  name: 'War Pilgrimage of Saint Methodius',
  baseList: 'Trench Pilgrims',
  rules: ['Anchorite Armoury', 'Anchorite Cloister', 'Chaste Order', 'Communicant Heresy', 'Followers of Saint Methodius', 'Mortal Sin', 'Treasure in Heaven'],
  armoury: [
    // Communicant Heresy et Mortal Sin : ni Communiant, ni engin de martyre
    ...baseArmoury.filter(
      (entry) => !methodiusRanged.includes(entry.item) && !['Communicant Cross', 'Martyrdom Device', 'Minenhelm'].includes(entry.item),
    ),
    { item: 'Automatic Rifle', cost: 40, maxPerWarband: 1 },
    { item: 'Machine Gun', cost: 40, maxPerWarband: 2 },
    { item: 'Submachine Gun', cost: 30, maxPerWarband: 1 },
    { item: 'Anti-Materiel Rifle', cost: 40 },
    { item: 'Autocannon', cost: 55 },
    { item: 'Gas Censer', cost: 50 },
    { item: 'Heavy Flamethrower', cost: 45 },
    { item: 'Trench Mortar', cost: 40 },
    { item: 'Gas Filters', cost: 5 },
    { item: 'Grand Anchorite', cost: 15, maxPerWarband: 1 },
    { item: 'Hallowed Anchorite', cost: 10, maxPerWarband: 1 },
    { item: 'Holy Diesel Engine', cost: 10 },
    { item: 'Piston Legs', cost: 10 },
    { item: 'Sacred Geometry', cost: 10, maxPerWarband: 1 },
    { item: 'Wrathful Cherub Face', cost: 20 },
  ],
  warriors: methodiusWarriors,
};

export const lists: SeedList[] = [trenchPilgrims, cavalcade, methodius];
