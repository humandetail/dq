import { enqueue, drain, inspectBuildPlacement, itemSaleQuote, newMatch } from '../src/game/m2/match.ts';
import { map } from '../src/game/m2/map.ts';

// Only normal commands, original starting resources and unmodified mainline events.
export function acquireInvoker(skin = false) {
  const run = newMatch('invoker-natural-' + skin, 17799);
  const initialGold = run.gold;
  const inputs = [];
  const advance = time => { run.clock.targetUs = time; while (drain(run, 10000) === 'pending') {} };
  const issue = action => {
    const id = 'natural-' + inputs.length;
    const atUs = run.queue.nowUs, goldBefore = run.gold;
    enqueue(run, { id, matchId: run.matchId, action });
    advance(run.queue.nowUs + 1);
    for (let step = 0; !run.commandResults[id] && step < 600; step++) advance(run.queue.nowUs + 100000);
    const result = run.commandResults[id];
    if (!result?.ok) throw Error(JSON.stringify({ action, result }));
    inputs.push({ atUs, action, result, goldBefore, goldAfter: run.gold });
    return result;
  };
  issue({ type: 'use-item', itemId: run.inventory.find(item => item.itemId === 'i004').id });
  // Q18 fills the worker bag, so the starter chest and keys land on the ground.
  issue({ type: 'drop-item', itemId: run.inventory.find(item => item.itemId === 'i006').id });
  for (const itemId of ['i401', 'i411']) {
    issue({ type: 'pick-up-item', itemId: run.inventory.find(item => item.itemId === itemId).id });
  }
  const opened = issue({ type: 'use-item', itemId: run.inventory.find(item => item.itemId === 'i411' && item.slot !== null).id });
  const chestLoot = run.inventory.find(item => item.id === opened.createdId).itemId;
  for (const item of [...run.inventory]) {
    if (itemSaleQuote(run, item, '祈祷神庙') !== undefined) issue({ type: 'sell-item', itemId: item.id, shop: '祈祷神庙' });
  }
  for (const item of run.inventory.filter(item => item.slot === null && ['i411', 'i412'].includes(item.itemId))) {
    issue({ type: 'pick-up-item', itemId: item.id });
    issue({ type: 'sell-item', itemId: item.id, shop: '祈祷神庙' });
  }
  if (run.gold < 5000) throw Error(`Starter sales cannot fund the advanced draw: ${run.gold}`);
  const draw = issue({ type: 'draw', draw: 'i003' });
  const card = run.cards.find(card => card.id === draw.createdId);
  if (card.card !== 'i511') throw Error(`Unexpected draw: ${card.card}`);
  issue({ type: 'choose-opening', card: run.openingCandidates[0] });
  const point = { x: -2528, y: 288 };
  if (!inspectBuildPlacement(run, { type: 'build-card', cardId: card.id, point }).ok) throw Error('Illegal build placement');
  const built = issue({ type: 'build-card', cardId: card.id, point });
  advance(run.queue.nowUs + 1000000);
  const tower = run.structures.find(tower => tower.id === built.createdId);
  if (tower.templateId !== 'H068') throw Error('Unexpected summon identity');
  issue({ type: 'learn-skill', towerId: tower.id, skillId: 'A287' });
  for (let i = 0; i < 3; i++) issue({ type: 'cast-hero', towerId: tower.id, skillId: 'A287' });
  for (let step = 0; tower.hero.level < 4 && run.phase === 'running' && step < 240; step++) {
    advance(run.queue.nowUs + 1000000);
    if (tower.hero.points && !tower.hero.ranks.A288) {
      issue({ type: 'learn-skill', towerId: tower.id, skillId: 'A288' });
      issue({ type: 'cast-hero', towerId: tower.id, skillId: 'A288' });
    }
  }
  if (run.phase !== 'running' || tower.hero.level !== 4 || tower.hero.ranks.A292 !== 1) throw Error('Natural progression failed');
  issue({ type: 'learn-skill', towerId: tower.id, skillId: 'A285' });
  issue({ type: 'learn-skill', towerId: tower.id, skillId: 'A286' });
  if (skin) issue({ type: 'choose-skin', towerId: tower.id, choice: 'S802' });
  if (tower.hero.paid.join(',') !== 'A287,A288,A285,A286') throw Error('Missing learned skill');
  if (!(tower.heroSpellReady.A292 > 0)) throw Error('No mainline Sun Strike');
  const proof = { seed: 17799, chestLoot, initialGold, inputs,
    normalAcquisitionAcceptance: true, controlledHero: false, skin,
    atUs: run.queue.nowUs, wave: run.wave, phase: run.phase, gold: run.gold,
    towerId: tower.id, templateId: tower.templateId, point: { x: tower.x, y: tower.y },
    hero: structuredClone(tower.hero), invoker: structuredClone(tower.invoker), cooldowns: structuredClone(tower.heroSpellReady),
    scope: 'Normal acquisition, build, natural combat XP, four learned skills and real Sun Strike; not full-match victory or every spell.' };
  return { run, proof };
}
