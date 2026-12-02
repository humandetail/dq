import { readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';

const json = path => JSON.parse(readFileSync(path, 'utf8'));
const objects = new Map(json('reference/map-6.25/units_abilitydata.json').map(row => [row.alias, row]));
for (const row of json('reference/map-6.25/war3map.w3a.json')) {
  const id = row.new.includes('\0') ? row.old : row.new;
  const object = { ...objects.get(row.old), ...objects.get(id) };
  for (const mod of row.mods) {
    if (mod.key === 'abuf') object[`BuffID${mod.level}`] = mod.value;
    if (mod.key === 'alev') object.levels = mod.value;
  }
  objects.set(id, object);
}
const strings = new Map();
for (const name of readdirSync('reference/map-6.25').filter(name => name.endsWith('strings.txt'))) {
  let id;
  for (const line of readFileSync(`reference/map-6.25/${name}`, 'utf8').split(/\r?\n/)) {
    const section = /^\[(.+)\]$/.exec(line);
    if (section) id = section[1];
    const pair = /^(Buffart|Bufftip|Buffubertip)=(.*)$/.exec(line);
    if (id && pair) { if (!strings.has(id)) strings.set(id, {}); strings.get(id)[pair[1]] = pair[2]; }
  }
}
// Each row follows the Web assignment to the actual source carrier, not a
// similarly named skill's button or its unused outer ability shell.
const states = [
  ['godsStrength', ['A063', 'A118'], 'match.ts:4849; hero-spells-batch-03.md'],
  ['overpower', ['T007', 'T144'], 'match.ts:8441; skill-overpower.md'],
  ['doomBloodlust', ['T110'], 'match.ts:4471; doom-devour-borrowed-skills.md:T311'],
  ['accuracySelfUntilUs', ['A071', 'A184', 'A211'], 'match.ts:2740; self-buff-batch-01.md'],
  ['accuracy', ['T065', 'T147', 'T262'], 'match.ts:2749; self-buff-batch-01.md:recipient innerfire'],
  ['frenzyUntilUs', ['N061', 'N062', 'N063'], 'match.ts:3048; tower-spells.ts:40'],
  ['flameGuard', ['A179'], 'match.ts:4784; hero-spells-batch-04.md:script periodic effect, no native BuffID'],
  ['soulBurn', ['I219', 'I220'], 'match.ts:6633; item-spell-control-batch-01.md:i224/i226'],
  ['doomCurse', ['A166'], 'match.ts:4733; doom.md'],
  ['corrosion', ['I202', 'I203'], 'match.ts:10500; item-weapon-effects-batch-01.md:i186/i188'],
  ['nativeCorrosion', ['T041', 'T042', 'T043'], 'match.ts:10134; creep-buffs-orbs-and-immolation.md'],
  ['poison,poisonAttackSlow', ['N093', 'N095', 'A011', 'A012'], 'match.ts:10106; creep-buffs-orbs-and-immolation.md'],
  ['howlArmor', ['N038', 'N039', 'N040'], 'match.ts:3188; tower-spells.ts:26'],
  ['waveArmor', ['T094'], 'match.ts:4966; hero-targeted-batch-02.md:A152'],
  ['enrageUntilUs', ['A024'], 'match.ts:3881; self-buff-batch-01.md'],
  ['runeBuffs.i719', ['I222'], 'match.ts:1210; item-runes-batch-01.md'],
  ['runeBuffs.i720', ['I223'], 'match.ts:1210; item-runes-batch-01.md'],
  ['runeBuffs.i721', ['I224'], 'match.ts:1210; item-runes-batch-01.md'],
  ['wispOverload', ['A112', 'A142', 'A143'], 'match.ts:2811; hero-spells.ts:wispOverload'],
  ['focusFire', ['T171'], 'match.ts:4136; focus-fire-native.md:A163'],
  ['empower', ['T198'], 'match.ts:4039; hero-spells-batch-04.md:A187'],
  ['pressTheAttack', ['T155', 'T156'], 'match.ts:4254; hero-targeted-batch-02.md:A133, script ability modifiers without BuffID'],
  ['divineEffects', ['T125', 'T126', 'T127', 'T128'], 'match.ts:2520; actual status keys, attribute modifiers without BuffID'],
  ['oracleEdict', ['T167'], 'match.ts:4079; hero-targeted-batch-02.md:A156, script resistance modifier without BuffID'],
  ['lifeBreakSlowUs', ['T119'], 'match.ts:4154; hero-spells-batch-02.md:A117'],
  ['doomWeave', ['T124'], 'match.ts:4482; doom-devour-borrowed-skills.md:T313, script armor modifier without BuffID'],
  ['doomTrack', ['T319'], 'match.ts:4535; doom-devour-borrowed-skills.md'],
  ['bountyArmor', ['A091'], 'match.ts:4600; bounty-hunter-tracking.md:native B090'],
  ['bountyMark', [], 'match.ts:7200; bounty-hunter-tracking.md:independent script reward mark, not B090'],
  ['decrepifyUntilUs', ['T098'], 'match.ts:4618; hero-spells-batch-02.md:A102'],
  ['doomFrostUntilUs', ['T224'], 'match.ts:5164; doom-devour-borrowed-skills.md:T318'],
  ['axeBleed,doomPoison', ['T052', 'T174'], 'match.ts:5371; area-active-batch-01.md:A055; doom-devour-borrowed-skills.md:T301'],
  ['bristleGooArmor', ['T203'], 'match.ts:5450; hero-spells-batch-04.md:A181, script armor modifier without BuffID'],
  ['bristleGooSlow', ['T204'], 'match.ts:12184; hero-spells-batch-04.md:A181'],
  ['searingChainsUntilUs', ['T185'], 'match.ts:5520; hero-spells-batch-04.md:A178'],
  ['pitNetUntilUs', ['T404'], 'match.ts:5576; hero-mixed-batch-02.md:A234'],
  ['firestormBurn', ['T403'], 'match.ts:5598; hero-mixed-batch-02.md:A233'],
  ['bearRootUntilUs', ['T141', 'T142'], 'match.ts:6412; native effect uses B136'],
  ['bearRoarUntilUs', ['N140', 'N141'], 'match.ts:6386; bear native roar'],
  ['doomRoarUntilUs', ['T301'], 'match.ts:4424; doom-devour-borrowed-skills.md'],
  ['iceBindingUntilUs', ['A017'], 'match.ts:4356; source B116'],
  ['tideCorrosion', ['T276'], 'match.ts:7051; projectile skillId T276'],
  ['phantomSlow', ['T131'], 'match.ts:7249; phantom-lancer-illusions.md:A122'],
  ['calldownSlow', ['T218', 'T219'], 'match.ts:7807; original missile slow carriers'],
  ['lichChainSlow', ['T226'], 'match.ts:7885; hero-mixed-batch-01.md:A200'],
  ['doomWave', ['T230'], 'match.ts:7925; explicit projectile spell T230'],
  ['illuminateBlindUntilUs', ['T409'], 'match.ts:3773; explicit original effect T409'],
  ['voidSlowUntilUs', ['T213'], 'match.ts:3551; skill-void.md:A192'],
  ['nativeSlow', ['N076', 'N077', 'N078'], 'match.ts:3132; tower-spells.ts:slow'],
  ['clapSlow', ['N012', 'N013', 'N014', 'N015', 'N087'], 'match.ts:3212; tower-spells.ts:clap'],
  ['hexUntilUs,hexSourceId', ['T049', 'T406'], 'match.ts:2647,7102; item-hex-effect.md and lion carrier'],
  ['enemy.armorBuff', ['N511', 'N517'], 'match.ts:9799,9822; N511 script armor has no BuffID, N517 native frost armor'],
  ['enemy.speedBuffUntilUs', ['N513', 'N520', 'N571'], 'match.ts:9810,9834; source skill identified by speedBuff 1.8/1.5/1.4'],
  ['enemy.barrier', ['N526', 'N575'], 'match.ts:9824; hits identifies N526 and damage identifies N575'],
  ['enemy.windwalk', ['N518', 'N527'], 'match.ts:9828; windwalk.speed distinguishes 1.1 and 3'],
  ['enemy.evasionUntilUs', ['N571'], 'match.ts:9834; source Wind Walk state'],
  ['enemy.form', ['N531', 'N532'], 'match.ts:9840; actual transformed unit'],
  ['weakAttackUntilUs,workerWeakUntilUs,circleWeakUntilUs', ['N519'], 'match.ts:9775,9832; actual weakness target callback'],
  ['boarVenom', ['T263', 'T264', 'T265', 'T266', 'T267', 'T268'], 'match.ts:10059; source b168-b173 abilList'],
  ['wraithMarkUntilUs', ['T011', 'T103'], 'match.ts:8019; hero-spells-batch-01.md:A034'],
  ['freezingFieldSlow', ['T006'], 'freezing-field.md:A016 aura'],
  ['shadowWindSlow', ['T092'], 'match.ts:7474; bounty-hunter-tracking.md:A090'],
  ['upheavalSlow', ['T190', 'T191', 'T192', 'T193'], 'match.ts:7456; hero-spells-batch-04.md:A174'],
  ['strafeUntilUs', ['A041'], 'match.ts:4838; native self buff'],
  ['untouchable', ['T140'], 'match.ts:8664; challenge-enemy-effects.md:N706-N708'],
  ['thunderClap', ['T254'], 'match.ts:9562; challenge-enemy-effects.md:N582-N584'],
  ['razorStormUntilUs', ['A206'], 'match.ts:3989; hero-mixed-batch-01.md'],
  ['fleetAura', ['T222'], 'match.ts:5113; hero-spells-batch-02.md:A082'],
  ['doomTotem', ['T322'], 'match.ts:4544; doom-devour-borrowed-skills.md'],
  ['chakraToken', ['T206'], 'match.ts:4016; hero-spells-batch-04.md:A190'],
  ['chakraHasteUntilUs', ['T211'], 'match.ts:4015; hero-spells-batch-04.md:A190 scepter'],
  ['seal', ['I270'], 'match.ts:6648; item-spell-control-batch-01.md:script life reservation, no native BuffID'],
  ['spectreRefraction', ['A231'], 'match.ts:4742; hero-mixed-batch-02.md:script four-second tally'],
  ['torrentLift,ravageLift', ['T212'], 'hero-spells-batch-02.md:A080; hero-mixed-batch-02.md:A236; script PauseUnit marker, no native BuffID'],
  ['stormHammerMarkUntilUs', ['T129'], 'match.ts:7841,7852; explicit B144 marker in both storm-hammer paths'],
  ['doomUntilUs', ['T253'], 'match.ts:6676; item-spell-control-batch-01.md:i281/I285 separate from stormHammerMarkUntilUs'],
  ['nightHunter.marks', [], 'night-state-and-regeneration.md:script marker abilities T214/215/255/256/257/258 have empty target masks, not an active Devotion aura'],
  ['oracleFlame', ['A155'], 'match.ts:4071; hero-targeted-batch-02.md:script stacks, no native BuffID'],
  ['quills', ['A182'], 'match.ts:5487; hero-spells-batch-04.md:script stack bookkeeping, no native BuffID'],
  ['graveUntilUs', ['N521'], 'match.ts:9547; npc-mainline-abilities-01.md:script lethal-damage guard'],
  ['diseaseClouds', ['N073', 'N074', 'N075'], 'match.ts:1863,1893; original disease abilities'],
  ['arcanePoisonUntilUs', ['A083'], 'match.ts:10150; orb-and-channel-batch-01.md:.01 second marker, no fabricated poison damage'],
  ['purge', ['N116', 'T169'], 'match.ts:3124,7771; tower purge and oracle original carrier'],
  ['oraclePauseUntilUs', [], 'match.ts:7775; T169 separate pause component; do not extend native Bprg past its own expiry'],
  ['dragonFrost', ['A013'], 'match.ts:10128; dragon-attack-passives.md:inherited frost breath'],
  ['leashes', ['A093', 'T093'], 'match.ts:8091; orb-and-channel-batch-01.md:native aerial shackle target only'],
  ['duelLockUntilUs', ['T143'], 'match.ts:12666; hero-targeted-batch-02.md:A135'],
  ['manaPotionUntilUs', ['I248'], 'match.ts:6832; source i326.abilList=I248,I101; DataB mana only, use BIrm rather than health variants', ['BIrm']],
  ['axeBloodlustUntilUs', ['T410'], 'match.ts:5436; skill-culling-blade.md:A057 bloodlust'],
  ['bearFrenzy,bearFrenzyBonus', ['A126', 'T137'], 'match.ts:6327; explicit original B137 and source abilities'],
  ['wispLink,wispLinked', ['A111'], 'match.ts:2788; script link without native BuffID'],
  ['furySwipes', ['A023'], 'match.ts:8688; script six-second attack contribution, no native BuffID'],
  ['razorStatic', [], 'match.ts:3650; A205 script siphoned-attack tally; distinct from native T229 channel markers'],
  ['doomDrain', [], 'match.ts:4672; A065/T323 script stolen-attack bonus, distinct from T058 native drain channel'],
  ['stoneGaze', [], 'skill-stone-gaze.md:A007 script PauseUnit and model color, not an active native aura Buff'],
  ['treeGrab.cleaveUntilUs', ['A068', 'A149'], 'match.ts:2706; native six-second B048 distinct from independently accumulated strength'],
  ['innerVitality', ['A115'], 'match.ts:2421; script low-health healing timer, no native BuffID'],
  ['dragonShape', ['A010', 'A239'], 'match.ts:enterHeroTransformation; dragon-attack-passives.md'],
  ['alchemistShape', ['A110'], 'match.ts:enterHeroTransformation; hero-spells-batch-03.md'],
  ['lycanShape', ['A169'], 'match.ts:enterHeroTransformation; hero-spells-batch-03.md'],
  ['weakenedUntilUs', ['T096'], 'match.ts:1790; late-enemy-effects.md:N573/m052 death uses q001/T096, B094 for eight seconds'],
  ['armorFrostUntilUs', [], 'match.ts:10039; npc-mainline-abilities-01.md:N517 melee chill is separate from BUfa armor; exact native chill BuffID not supplied by source fields'],
  ['oraclePromise', ['A157'], 'match.ts:4089; hero-targeted-batch-02.md:script health tally on target, no native BuffID'],
  ['impaleLift', ['A236'], 'match.ts:7080; hero-mixed-batch-02.md:script height/control state, no native BuffID'],
];
const records = states.map(([state, abilities, evidence, displayBuffs]) => ({ state, evidence, displayBuffs,
  abilities: abilities.map(id => {
    if (!objects.has(id)) throw Error(`Missing original ability ${id}`);
    const object = objects.get(id);
    const buffIds = [...new Set(Object.entries(object).filter(([key]) => key.startsWith('BuffID') && Number(key.slice(6)) <= object.levels)
      .flatMap(([, value]) => String(value).split(',')).filter(value => value && value !== '_'))];
    return { id, code: object.code, buffs: buffIds.map(id => ({ id, ...strings.get(id), levels: Object.entries(object)
      .filter(([key, value]) => key.startsWith('BuffID') && String(value).split(',').includes(id)).map(([key]) => Number(key.slice(6))) })) };
  }) }));
const buffIds = [...new Set(records.flatMap(row => row.abilities.flatMap(ability => ability.buffs
  .filter(buff => (!row.displayBuffs || row.displayBuffs.includes(buff.id)) && buff.Buffart?.split(',')[0].trim() && buff.Buffart !== '_').map(buff => buff.id))))];
execFileSync(process.execPath, ['tools/import-client-icons.mjs', process.argv[2], 'reference/warcraft-client',
  `--only=${buffIds.join(',')}`, '--report=docs/client-parity-buff-import.json'], { stdio: 'inherit' });
const icons = json('src/assets/original-icons/index.json');
const labels = json('src/game/m2/original-buff-labels.json');
// The mana potion's native field lists health variants too, but its DataB-only
// configuration activates BIrm. Remove only those explicitly inactive IDs.
for (const row of records) if (row.displayBuffs) for (const ability of row.abilities) for (const buff of ability.buffs) {
  if (!buffIds.includes(buff.id)) { delete icons[buff.id]; delete labels[buff.id]; }
}
for (const id of buffIds) {
  const { Bufftip, Buffubertip } = strings.get(id) ?? {};
  const clean = text => text?.replace(/\|c[0-9a-f]{8}/gi, '').replace(/\|r/g, '').replace(/\|n/g, '\n').replace(/^"|"$/g, '').trim();
  if (Bufftip) labels[id] = { Bufftip: clean(Bufftip), Buffubertip: clean(Buffubertip) };
}
for (const row of records) for (const ability of row.abilities) for (const buff of ability.buffs) {
  buff.icon = icons[buff.id]?.default;
  buff.disposition = row.displayBuffs && !row.displayBuffs.includes(buff.id) ? 'inactive-native-variant' :
    !strings.has(buff.id) ? 'undefined-original-buff' :
    !buff.Buffart || buff.Buffart === ',' || buff.Buffart === '_' ? 'empty-original-art' :
      buff.icon ? 'original-icon-imported' : 'original-icon-not-found';
}
for (const row of records) row.disposition = row.abilities.some(ability => ability.buffs.length)
  ? 'native-buff-resolved' : 'script-state-without-native-buff';
writeFileSync('src/game/m2/original-buff-labels.json', JSON.stringify(labels, null, 2) + '\n');
writeFileSync('src/assets/original-icons/index.json', JSON.stringify(icons, null, 2) + '\n');
writeFileSync('docs/client-parity-buff-states.json', JSON.stringify({
  sources: Object.fromEntries(['units_abilitydata.json', 'war3map.w3a.json', 'units_commonabilitystrings.txt'].map(name =>
    [name, createHash('sha256').update(readFileSync(`reference/map-6.25/${name}`)).digest('hex')])),
  states: records,
}, null, 2) + '\n');
