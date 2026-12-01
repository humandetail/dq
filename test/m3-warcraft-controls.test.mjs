import assert from 'node:assert/strict';
import {test} from 'node:test';
import {newMatch, enqueue, drain, containmentLimit} from '../src/game/m2/match.ts';
import {welfareGold} from '../src/game/m2/combat.ts';
import {map} from '../src/game/m2/map.ts';
const advance = (state, time) => {state.clock.targetUs = time; while (drain(state, 10000) === 'pending') {}};
const issue = (state, id, action) => { assert.equal(enqueue(state, {id, matchId:state.matchId, action}), true); advance(state, state.queue.nowUs + 1); };
test('new matches use team one-player capacity and the source team welfare curve', () => {
 const state = newMatch('team', 42);
 assert.equal(state.rulesMode, 'team-one'); assert.equal(containmentLimit(state), 70);
 delete state.rulesMode; assert.equal(containmentLimit(state), 100);
 assert.equal(welfareGold(5, 140000), Math.floor((5000 + 140000 / 142000 * 1000) * 1.15));
 assert.equal(welfareGold(5, 0), 0);
 assert.ok(welfareGold(55, 1e12) < 55 * 2200 * 1.15);
 assert.notEqual(welfareGold(5, 140000, 'personal'), welfareGold(5, 140000));
});
test('shift moves execute in order after a JSON snapshot, and a normal stop clears the queue', () => {
 let state = newMatch('queue', 42); const start = {...state.worker};
 const first = {x:start.x + 80, y:start.y}; const second = {x:start.x, y:start.y + 80};
 issue(state, 'first', {type:'move-worker',point:first});
 issue(state, 'second', {type:'move-worker',point:second,queued:true});
 assert.equal(state.playerOrders[-1].waiting.length, 1);
 assert.equal(enqueue(state,{id:'second',matchId:state.matchId,action:{type:'move-worker',point:second,queued:true}}),false);
 state = JSON.parse(JSON.stringify(state));
 advance(state, 260000); assert.equal(state.commandResults.first.ok, true);
 advance(state, 900000); assert.equal(state.commandResults.second.ok, true);
 assert.ok(Math.hypot(state.worker.x-second.x,state.worker.y-second.y) <= 2);
 issue(state,'third',{type:'move-worker',point:first});
 issue(state,'fourth',{type:'move-worker',point:second,queued:true});
 issue(state,'stop',{type:'stop-worker'});
 assert.equal(state.approach,null); assert.equal(state.playerOrders[-1].waiting.length,0);
 assert.equal(state.commandResults.fourth.ok,false);
});
test('patrol survives a snapshot, changes direction, and hold cancels movement', () => {
 let state = newMatch('patrol', 42); const origin = {...state.worker};
 issue(state,'patrol',{type:'unit-order',unitId:-1,order:'patrol',point:{x:origin.x+60,y:origin.y}});
 advance(state,250000);
 assert.equal(state.unitStances[-1].returning,true);
 state = structuredClone(state); advance(state,450000);
 assert.ok(Math.abs(state.worker.x-origin.x) < 20);
 issue(state,'hold',{type:'unit-order',unitId:-1,order:'hold'});
 const held = {...state.worker}; advance(state,700000);
 assert.deepEqual(state.worker,held); assert.equal(state.unitStances[-1].kind,'hold');
});
test('following a removed ally terminates without moving to a stale target', () => {
 const state = newMatch('follow', 42);
 state.structures.push({id:900,templateId:'n001',x:map.worker.x+200,y:map.worker.y,radius:32,population:1,qualification:null,pending:null});
 issue(state,'follow',{type:'unit-order',unitId:-1,order:'follow',targetId:900});
 advance(state,100000); assert.ok(state.approach);
 state.structures=[]; advance(state,140000);
 assert.equal(state.unitStances[-1],undefined);
});

test('the 35-order limit rejects overflow and replacement cancels every pending command', () => {
 const state=newMatch('queue-limit',42),origin={...state.worker};
 issue(state,'move',{type:'move-worker',point:{x:origin.x+500,y:origin.y}});
 for(let index=0;index<36;index++) issue(state,`queued-${index}`,{type:'move-worker',point:origin,queued:true});
 assert.equal(state.playerOrders[-1].waiting.length,35);
 assert.deepEqual(state.commandResults['queued-35'],{ok:false,reason:'closed'});
 issue(state,'stop',{type:'stop-worker'});
 assert.ok(Array.from({length:35},(_,index)=>state.commandResults[`queued-${index}`]).every(result=>result.ok===false));
});

test('mainline bear movement stays locked while hold remains available', () => {
 const state=newMatch('fixed-bear',42);
 state.summons=[{id:900,templateId:'n255',x:state.worker.x,y:state.worker.y,radius:72,population:0,qualification:null,pending:null,
  bear:{inheritedAttack:0,scepter:false,gear:{}}}];
 issue(state,'move-bear',{type:'move-wolf',unitId:900,point:{x:state.worker.x+100,y:state.worker.y}});
 assert.equal(state.commandResults['move-bear'].ok,false);
 issue(state,'patrol-bear',{type:'unit-order',unitId:900,order:'patrol',point:{x:state.worker.x+100,y:state.worker.y}});
 assert.equal(state.commandResults['patrol-bear'].ok,false);
 issue(state,'hold-bear',{type:'unit-order',unitId:900,order:'hold'});
 assert.equal(state.commandResults['hold-bear'].ok,true);
});
