import assert from 'node:assert/strict';
import {test} from 'node:test';
import {scheduleEvent} from '../src/game/event-queue.ts';
import {newHero} from '../src/game/m2/hero.ts';
import {map} from '../src/game/m2/map.ts';
import {newMatch,enqueue,drain,combatAttributes} from '../src/game/m2/match.ts';

function advance(state,time){state.clock.targetUs=time;while(drain(state,10000)==='pending'){}}
function fixture(){const state=newMatch('riki',47);state.queue.pending=[];const hero=newHero('H070');hero.level=20;hero.points=20;hero.natural={STR:0,AGI:100,INT:100};const tower={...map.worker,id:900,templateId:'H070',radius:72,population:20,qualification:null,pending:null,hero,autoModes:{A313:false}};state.structures=[tower];state.nextId=2000;return{state,tower};}
function enemy(tower,id,x,y=0,armor=0,abilities=[]){const point={x:tower.x+x,y:tower.y+y};return {...point,id,unitId:'m001',layer:'ground',hp:1e8,maxHp:1e8,mana:0,armor,points:1,speed:0,radius:2,initialOverlaps:[],abilities,wave:1,previousWaypoint:null,waypoint:map.entryWaypoint,path:[{x:point.x+100,y:point.y}]};}
function issue(state,action){const id='riki-'+state.queue.nowUs;enqueue(state,{id,matchId:state.matchId,action});advance(state,state.queue.nowUs+1);assert.ok(state.commandResults[id].ok,JSON.stringify(state.commandResults[id]));}
function cast(state){issue(state,{type:'cast-hero',towerId:900,skillId:'A313'});advance(state,state.queue.pending.find(e=>e.payload.type==='hero-spell').dueUs);return state.queue.nowUs;}
function shoot(state){scheduleEvent(state.queue,0,{type:'weapon-ready',towerId:900});advance(state,state.queue.nowUs);advance(state,state.queue.pending.find(e=>e.payload.type==='weapon-fire').dueUs);return state.recentHits?.find(hit=>hit.targetId===950)?.amount??0;}

test('Permanent Invisibility learns six permanent100 agility gains without active skill or fabricated evasion',()=>{
 const{state,tower}=fixture();for(let rank=1;rank<=6;rank++){issue(state,{type:'learn-skill',towerId:900,skillId:'A312'});assert.equal(tower.hero.natural.AGI,100+100*rank);assert.equal(combatAttributes(state,tower).AGI,100+100*rank);}assert.equal(tower.hero.points,14);
});

test('Riki mirrors retain learned agility and the chosen skin without acquiring active Tricks', () => {
  for (const skin of [false, true]) {
    const {state, tower} = fixture();
    issue(state, {type:'learn-skill', towerId:900, skillId:'A312'});
    issue(state, {type:'learn-skill', towerId:900, skillId:'A313'});
    if (skin) issue(state, {type:'choose-skin', towerId:900, choice:'S496'});
    state.inventory = [{id:910, itemId:'i274', towerId:900, slot:0, point:{...map.worker}, charges:0}];
    const attributes = {...combatAttributes(state, tower)};
    issue(state, {type:'cast-equipment', towerId:900, itemId:910});
    const image = state.summons.at(-1);
    assert.equal(image.templateId, skin ? 'G109' : 'H070');
    assert.deepEqual(combatAttributes(state, image), attributes);
    issue(state, {type:'learn-skill', towerId:900, skillId:'A312'});
    assert.equal(combatAttributes(state, tower).AGI, attributes.AGI + 100);
    assert.deepEqual(combatAttributes(state, image), attributes);
    const id = 'mirror-tricks';
    assert.ok(enqueue(state, {id, matchId:state.matchId,
      action:{type:'cast-hero', towerId:image.id, skillId:'A313'}}));
    advance(state, state.queue.nowUs + 1);
    assert.deepEqual(state.commandResults[id], {ok:false, reason:'missing'});
    const restored = structuredClone(state);
    assert.equal(restored.summons[0].templateId, image.templateId);
    assert.deepEqual(combatAttributes(restored, restored.summons[0]), attributes);
  }
});

test('Backstab uses the owner angle, includes both rear quadrants and excludes exact0/90/270/front boundaries',()=>{
 for(let rank=1;rank<=6;rank++)for(const [x,y,back]of[[100,50,true],[100,-50,true],[100,0,false],[0,100,false],[0,-100,false],[-100,50,false]]){
  const{state,tower}=fixture();tower.hero.ranks={A311:rank};state.enemies=[enemy(tower,950,x,y,10000)];
  const without=structuredClone(state);without.structures[0].hero.ranks={};const base=shoot(without),hit=shoot(state);
  assert.ok(Math.abs(hit-base-(back?50*rank*1.05*1.1:0))<1e-8,JSON.stringify({rank,x,y,base,hit}));
 }
});

test('Tricks commits one immediate pulse plus rank+1 one-second pulses and restores mid-loop independently',()=>{
 for(let rank=1;rank<=6;rank++){
  const{state,tower}=fixture();tower.hero.ranks={A311:2,A313:rank};state.enemies=[enemy(tower,950,600),enemy(tower,951,600.01),enemy(tower,952,0,0,0,['Amim'])];
  const start=cast(state);assert.equal(state.recentHits.length,2);assert.equal(tower.heroSpellReady.A313,start+12000000);
  assert.equal(new Set(state.battleAnimations.filter(f=>f.unitId==='riki-cloud').map(f=>f.instanceId)).size,3);
  advance(state,start+500000);const restored=structuredClone(state);advance(restored,start+(rank+1)*1000000-1);assert.equal(restored.recentHits.length,2*(rank+1));
  advance(restored,start+(rank+1)*1000000);assert.equal(restored.recentHits.length,2*(rank+2));assert.equal(restored.structures[0].rikiTricks,undefined);
  assert.equal(restored.queue.pending.some(e=>e.payload.type==='riki-tricks'),false);assert.equal(restored.recentHits.some(h=>h.targetId===951),false);
 }
});

test('Tricks reads current attack/AGI/Backstab rank on every pulse, but does not double Backstab in a rear quadrant',()=>{
 const{state,tower}=fixture();tower.hero.ranks={A311:1,A313:1};state.enemies=[enemy(tower,950,100,50),enemy(tower,951,-100,50)];const start=cast(state);
 assert.equal(state.recentHits[0].amount,state.recentHits[1].amount);
 const first=state.recentHits[0].amount;tower.hero.natural.AGI+=100;tower.hero.ranks.A311=2;
 advance(state,start+1000000);const next=state.recentHits.slice(-2);assert.equal(next[0].amount,next[1].amount);assert.ok(next[0].amount>first+150);
});

test('Tricks timers are replaced on recast, current rank controls the end, and source removal cancels damage',()=>{
 const{state,tower}=fixture();tower.hero.ranks={A313:1};state.enemies=[enemy(tower,950,100)];const start=cast(state);const old=tower.rikiTricks.timerId;
 advance(state,start+100001);tower.heroSpellReady.A313=state.queue.nowUs;cast(state);assert.notEqual(tower.rikiTricks.timerId,old);assert.equal(state.queue.pending.some(e=>e.timerId===old),false);
 tower.hero.ranks.A313=3;advance(state,state.queue.nowUs+2000000);assert.ok(tower.rikiTricks);
 const hits=state.recentHits.length;state.structures=[];advance(state,state.queue.nowUs+5000000);assert.equal(state.recentHits.length,hits);assert.equal(state.queue.pending.some(e=>e.payload.type==='riki-tricks'),false);
});

test('A real i274 image applies Backstab using current owner position/rank/AGI rather than its own front position',()=>{
 const{state,tower}=fixture();tower.hero.ranks={A311:1};state.inventory=[{id:910,itemId:'i274',towerId:900,slot:0,point:{...map.worker},charges:0}];
 state.enemies=[enemy(tower,950,100,50)];issue(state,{type:'cast-equipment',towerId:900,itemId:910});
 const image=state.summons.at(-1);image.x=tower.x+200;image.y=tower.y;
 tower.hero.ranks.A311=3;tower.hero.natural.AGI=200;
 scheduleEvent(state.queue,0,{type:'weapon-ready',towerId:image.id});advance(state,state.queue.nowUs);
 const without=structuredClone(state);without.structures[0].hero.ranks={};
 const impact=state.queue.pending.find(e=>e.payload.type==='weapon-fire'&&e.payload.towerId===image.id);
 assert.ok(impact);advance(without,impact.dueUs);advance(state,impact.dueUs);
 const base=without.recentHits.find(h=>h.casterId===image.id).amount,hit=state.recentHits.find(h=>h.casterId===image.id).amount;
 const stats=combatAttributes(state,tower);const bonus=1.5*stats.AGI*(1+.0006*stats.STR);
 assert.ok(Math.abs(hit-base-bonus)<1e-8,JSON.stringify({base,hit,bonus}));assert.equal(image.summon.illusion,true);
});

test('Tricks invokes existing native attack equipment and keeps three cloud instances independent after snapshot',()=>{
 const{state,tower}=fixture();tower.hero.ranks={A313:1};state.inventory=[{id:901,itemId:'i149',towerId:900,slot:0,point:{...map.worker},charges:0}];
 state.enemies=[enemy(tower,950,100)];const start=cast(state);
 assert.equal(tower.equipmentFrost.i149.targetId,950);const restored=structuredClone(state);
 assert.equal(new Set(restored.battleAnimations.filter(f=>f.unitId==='riki-cloud').map(f=>f.instanceId)).size,3);
 advance(restored,start+1000000);assert.ok(restored.structures[0].equipmentFrost.i149.stopUs>=start+2000000);
});
