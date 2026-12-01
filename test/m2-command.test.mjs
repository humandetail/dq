import assert from 'node:assert/strict';
import {test} from 'node:test';
import {newMatch,enqueue,drain} from '../src/game/m2/match.ts';
import {newHero} from '../src/game/m2/hero.ts';
import {map} from '../src/game/m2/map.ts';
const submit=(state,id,action)=>{enqueue(state,{id,matchId:state.matchId,action});state.clock.targetUs+=1;while(drain(state,10000)==='pending'){}return state.commandResults[id];};
test('command auto modes survive snapshot and default on in a new match',()=>{
 const state=newMatch('command',42);state.structures=[{id:900,templateId:'H021',x:0,y:0,radius:72,population:20,qualification:null,pending:null,hero:newHero('H021')}];
 assert.equal(submit(state,'off',{type:'set-auto-mode',towerId:900,key:'A068',enabled:false}).ok,true);
 const restored=structuredClone(state);assert.equal(restored.structures[0].autoModes.A068,false);
 assert.equal(submit(restored,'on',{type:'set-auto-mode',towerId:900,key:'A068',enabled:true}).ok,true);
 assert.equal(submit(restored,'bad',{type:'set-auto-mode',towerId:900,key:'unknown',enabled:false}).ok,false);
 assert.equal(newMatch('fresh',42).structures.length,0);
});
test('worker move uses approach path and stop cancels it',()=>{
 const state=newMatch('worker-command',42);const start={...state.worker};
 enqueue(state,{id:'move',matchId:state.matchId,action:{type:'move-worker',point:{x:start.x+200,y:start.y}}});state.clock.targetUs=100000;while(drain(state,10000)==='pending'){}
 assert.ok(state.worker.x>start.x);assert.ok(state.approach);
 assert.equal(submit(state,'stop',{type:'stop-worker'}).ok,true);assert.equal(state.approach,null);
 assert.equal(state.commandResults.move.ok,false);
});
test('fixed tower focus accepts only reachable enemies and releases invalid targets',()=>{
 const state=newMatch('focus-command',42);
 const tower={id:900,templateId:'n001',x:0,y:0,radius:72,population:2,qualification:null,pending:null};
 state.structures=[tower];state.enemies=[{id:901,unitId:'m001',x:100,y:0,hp:100000,maxHp:100000,mana:0,armor:0,points:1,layer:'ground',radius:16,speed:0,waypoint:0,previousWaypoint:null,initialOverlaps:[]}];
 assert.equal(submit(state,'focus',{type:'focus-target',towerId:900,targetId:901}).ok,true);
 assert.equal(tower.focusTarget,901);
 state.enemies[0].x=10000;
 assert.equal(submit(state,'distant',{type:'focus-target',towerId:900,targetId:901}).ok,false);
 assert.equal(submit(state,'release',{type:'focus-target',towerId:900}).ok,true);
 assert.equal(tower.focusTarget,undefined);
 assert.deepEqual({x:tower.x,y:tower.y},{x:0,y:0});
});

test('ground drop uses the requested point and fixed towers cannot drop beyond the original 1000 range', () => {
 const state = newMatch('point-drop', 42);
 const tower = { ...map.worker, id: 900, templateId: 'H019', hero: newHero('H019'), radius: 72, population: 20, pending: null, qualification: null };
 state.structures = [tower];
 state.inventory = [{ id: 901, itemId: 'i109', towerId: 900, slot: 0, charges: 0, point: { ...map.worker } }];
 const point = { x: tower.x + 200, y: tower.y };
 assert.equal(submit(state, 'drop', { type: 'drop-item', itemId: 901, point }).ok, true);
 assert.deepEqual(state.inventory[0].point, point);
 assert.equal(state.inventory[0].slot, null);
 state.inventory[0].slot = 0;
 state.inventory[0].towerId = 900;
 assert.equal(submit(state, 'far', { type: 'drop-item', itemId: 901, point: { x: tower.x + 1001, y: tower.y } }).reason, 'range');
 assert.equal(state.inventory[0].slot, 0);
 const distantPoint = { x: state.worker.x + 1200, y: state.worker.y };
 state.inventory.push({ id: 902, itemId: 'i193', slot: 0, charges: 0, point: { ...state.worker } });
 assert.equal(submit(state, 'walk-drop', { type: 'drop-item', itemId: 902, point: distantPoint }), undefined);
 assert.equal(state.inventory[1].slot, 0);
 const restored = structuredClone(state);
 restored.clock.targetUs = 2_000_000;
 while (drain(restored, 10000) === 'pending') {}
 assert.equal(restored.commandResults['walk-drop'].ok, true);
 assert.deepEqual(restored.inventory[1].point, distantPoint);
 assert.equal(restored.inventory[1].slot, null);
});

test('selected buyer receives purchases even with a full worker inventory, including after restore', () => {
 const state = newMatch('selected-buyer', 42);
 const tower = { ...map.worker, id: 900, templateId: 'H019', hero: newHero('H019'), radius: 72, population: 20, pending: null, qualification: null };
 state.structures = [tower];
 state.inventory = Array.from({ length: 6 }, (_, slot) => ({ id: 910 + slot, itemId: 'i109', slot, charges: 0, point: { ...map.worker } }));
 const result = submit(state, 'buy', { type: 'buy-item', itemId: 'i109', towerId: 900 });
 assert.equal(result.ok, true);
 assert.equal(state.inventory.find(item => item.id === result.createdId).towerId, 900);
 state.mysteryShopOpen = true;
 state.mysteryStock = { i235: 1 };
 const ward = submit(state, 'buy-ward', { type: 'buy-special', shop: 'mystery', itemId: 'i235', towerId: 900 });
 assert.equal(ward.ok, true);
 assert.equal(state.inventory.find(item => item.id === ward.createdId).towerId, 900);
 assert.equal(state.mysteryStock.i235, 0);
 const restored = structuredClone(state);
 const gold = restored.gold;
 assert.equal(submit(restored, 'gone', { type: 'buy-item', itemId: 'i109', towerId: 999 }).reason, 'missing');
 assert.equal(restored.gold, gold);
 restored.shopRestock = {};
 assert.equal(submit(restored, 'worker-full', { type: 'buy-item', itemId: 'i109' }).reason, 'full');
});
