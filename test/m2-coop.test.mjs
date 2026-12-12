import {test} from 'node:test';
import {scheduleEvent} from "../src/game/event-queue.ts";
import {newHero} from "../src/game/m2/hero.ts";
import {killExperience} from "../src/game/m2/combat.ts";
import assert from 'node:assert/strict';
import {pairPlayers,guestView} from '../src/game/m2/coop.ts';
import {newMatch,creditTime,drain,enqueue,removeDeadEnemy} from '../src/game/m2/match.ts';
import {map,mapVersion} from '../src/game/m2/map.ts';

function setup() {
  const state = newMatch('coop',47);
  const guest = newMatch('ally',48);
  for (const player of [state,guest]) {
    player.inventory=[];
    player.books=[];
    player.openingChoicesUnlocked=true;
  }
  pairPlayers(state,guest);
  return state;
}
function advance(state,ms) {
  creditTime(state,ms);
  while (drain(state,4096)==='pending') {}
}
function submit(state,seat,id,action) {
  assert.ok(enqueue(state,{matchId:state.matchId,seat,id,action}));
  state.clock.targetUs++;
  advance(state,0);
  return state.commandResults[id];
}
function choose(state) {
  for (const seat of [0,1]) {
    const player = seat ? state.partner : state;
    assert.ok(submit(state,seat,'opening'+seat,{type:'choose-opening',card:player.openingCandidates[seat]}).ok);
    if (!seat) {
      advance(state,60000);
      assert.equal(state.wave,0);
      assert.equal(state.partner.cards.length,0);
    }
  }
}

test('co-op waits for both choices and separates purchases, slots and transfers',()=>{
  const state=setup();
  choose(state);
  const gold=state.gold;
  const purchase=submit(state,1,'buy',{type:'buy-item',itemId:'i101'});
  assert.ok(purchase.ok);
  assert.equal(state.gold,gold);
  assert.ok(state.partner.gold<gold);
  const itemId=purchase.createdId;
  assert.ok(guestView(state).inventory.some(item=>item.id===itemId));
  assert.equal(state.inventory.length,0);
  assert.ok(submit(state,1,'give',{type:'give-item',itemId}).ok);
  assert.equal(state.partner.inventory.length,0);
  assert.equal(state.inventory[0].id,itemId);
  assert.equal(submit(state,1,'repeat',{type:'give-item',itemId}).ok,false);
  assert.equal(state.seat,0);
});

test('co-op resolves contested placement once and protects allied towers and kill income',()=>{
  const state=setup();
  choose(state);
  const point=mapVersion==='m2-map-5'?{x:-288,y:-160}:{x:-2240,y:832};
  state.worker={...point};
  state.partner.worker={...point};
  const build={type:'build-worker-tower',tower:'n001',point};
  for (const seat of [1,0]) assert.ok(enqueue(state,{seat,matchId:state.matchId,id:'build'+seat,action:build}));
  advance(state,3000);
  assert.equal(state.commandResults.build1.ok,true);
  assert.equal(state.commandResults.build0.ok,false);
  assert.equal(state.structures.length,1);
  assert.equal(state.population,0);
  assert.ok(state.partner.population>0);
  const tower=state.structures[0];
  assert.equal(tower.seat,1);
  assert.equal(submit(state,0,'steal',{type:'recycle-tower',towerId:tower.id}).ok,false);
  const gold=state.gold, allyGold=state.partner.gold;
  const enemy={...map.entry,id:state.nextId++,unitId:'echm',hp:0,layer:'ground',points:1,wave:1};
  state.enemies.push(enemy);
  assert.ok(removeDeadEnemy(state,enemy.id,tower.id));
  assert.equal(state.gold,gold);
  assert.ok(state.partner.gold>allyGold);
  assert.equal(state.partner.kills,1);
  assert.equal(state.seat,0);
});

test('co-op splits kill experience between players first, then between their nearby heroes',()=>{
  const state=setup();
  choose(state);
  for (const seat of [0,0,1]) {
    state.structures.push({...map.entry,seat,id:state.nextId++,templateId:'H021',radius:72,
      population:20,qualification:null,pending:null,hero:newHero('H021')});
  }
  const enemy={...map.entry,id:state.nextId++,unitId:'echm',hp:0,layer:'ground',points:1,wave:1};
  state.enemies.push(enemy);
  const xp=killExperience(enemy.unitId);
  assert.ok(xp>0);
  removeDeadEnemy(state,enemy.id,state.structures[2].id);
  assert.deepEqual(state.structures.map(tower=>tower.hero.xp),[Math.floor(xp/4),Math.floor(xp/4),Math.floor(xp/2)]);
});

test('co-op shares one containment failure and settles each kill score',()=>{
  const state=setup();
  choose(state);
  state.kills=100;
  state.partner.kills=200;
  const area=map.containment;
  state.enemies.push({
    x:(area.minX+area.maxX)/2,y:(area.minY+area.maxY)/2,id:state.nextId++,unitId:'echm',
    layer:'ground',radius:16,hp:100,points:101,wave:1,initialOverlaps:[],
  });
  scheduleEvent(state.queue,1,{type:'start-wave',index:0});
  advance(state,1);
  const guest=guestView(state);
  assert.equal(state.phase,'failed');
  assert.equal(guest.phase,'failed');
  assert.equal(guest.result.reason,'capacity');
  assert.equal(state.killScore,2);
  assert.equal(guest.killScore,5);
});
