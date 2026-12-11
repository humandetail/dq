import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {test} from 'node:test';
import {newMatch,enqueue,drain,heroSkins,restoreHeroState} from '../src/game/m2/match.ts';
import {newHero,learnableSkills} from '../src/game/m2/hero.ts';
import {map} from '../src/game/m2/map.ts';
import {heroExchangeOffers,mallHeroLimit} from '../src/game/m2/hero-exchange.ts';
import {cardTemplates,summonCards} from '../src/game/m2/content.ts';
import offers from '../src/game/v17/hero-exchanges.json' with {type:'json'};
function issue(state,action) {
  assert.ok(enqueue(state,{id:'action-'+state.clock.targetUs,matchId:state.matchId,action}));
  const id='action-'+state.clock.targetUs;
  state.clock.targetUs++;
  while(drain(state,1000)==='pending') {}
  return state.commandResults[id];
}
function fixture(base='H019') {
  const state=newMatch('skin-and-exchange',47);
  state.queue.pending=[];
  const hero=newHero(base);
  const tower={...map.worker,id:900,templateId:base,hero,population:20,radius:72,pending:null,qualification:null};
  state.structures=[tower];state.nextId=1000;
  restoreHeroState(state,false);
  return {state,tower};
}
test('all fourteen native shop rows have their actual summon card and can be exchanged exactly once',()=>{
  const raw=readFileSync(new URL('../reference/map-17.2.6/files/scripts/model/item.lua',import.meta.url),'utf8');
  const block=/local Wshop_Item_Data = \{([\s\S]*?)\n\}/.exec(raw)[1];
  assert.deepEqual([...block.matchAll(/\{"(i\d{3})",/g)].map(m=>m[1]),offers.map(o=>o.id));
  assert.equal(offers.length,14);
  for(const offer of offers) {
    const {state}=fixture();state.structures=[];
    state.cards=[{id:901,card:'i551',slot:0,point:{...state.worker},hp:75,charges:1}];
    const result=issue(state,{type:'exchange-hero',offer:offer.id});
    assert.equal(result.ok,true,offer.id);
    assert.equal(state.cards.find(c=>c.id===result.createdId).card,offer.card);
    assert.ok(cardTemplates.get(offer.card)?.root,offer.id);
    assert.equal(summonCards.get(offer.card).targetUnitId,cardTemplates.get(offer.card).root);
    assert.equal(heroExchangeOffers.get(offer.id).cost,0);
    assert.deepEqual(state.mallHeroClaims,[offer.id]);
    assert.equal(issue(state,{type:'exchange-hero',offer:offer.id}).reason,'stock');
  }
});
test('mall cap follows actual wave 36 and 41 boundaries; unavailable materials never consume a claim',()=>{
  assert.deepEqual([0,35,36,40,41,55].map(mallHeroLimit),[1,1,2,2,3,3]);
  for(const [wave,claims] of [[35,['i549']],[40,['i549','i548']],[41,['i549','i548','i547']]]) {
    const {state}=fixture();state.wave=wave;state.mallHeroClaims=claims;
    assert.equal(issue(state,{type:'exchange-hero',offer:'i543'}).reason,'stock');
    assert.deepEqual(state.mallHeroClaims,claims);
  }
  const {state}=fixture();
  assert.equal(issue(state,{type:'exchange-hero',offer:'i543'}).reason,'materials');
  assert.equal(state.mallHeroClaims,undefined);
});
test('every skin restores its base hero, skills, cooldowns, auto modes, paid skills and natural attributes after save recovery',()=>{
  for(const skin of heroSkins) {
    let {state,tower}=fixture(skin.from);
    const ids=learnableSkills(skin.from).map(s=>s.skillId);
    tower.hero.ranks=Object.fromEntries(ids.map(id=>[id,1]));tower.hero.paid=[...ids];
    tower.heroSpellReady=Object.fromEntries(ids.map(id=>[id,50_000_000]));
    tower.autoModes=Object.fromEntries(ids.map(id=>[id,true]));
    restoreHeroState(state,false);
    const before=structuredClone(tower);
    assert.equal(issue(state,{type:'choose-skin',towerId:900,choice:skin.choice}).ok,true,skin.choice);
    const unchanged=structuredClone(tower.hero.natural);
    assert.equal(issue(state,{type:'choose-skin',towerId:900,choice:skin.choice}).ok,false,skin.choice);
    assert.deepEqual(tower.hero.natural,unchanged);
    state=JSON.parse(JSON.stringify(state));restoreHeroState(state,false);tower=state.structures[0];
    assert.equal(issue(state,{type:'choose-skin',towerId:900,choice:'default'}).ok,true,skin.choice);
    assert.equal(tower.templateId,skin.from);
    assert.deepEqual(tower.hero.natural,before.hero.natural,skin.choice);
    assert.deepEqual(tower.hero.ranks,before.hero.ranks,skin.choice);
    assert.deepEqual(tower.hero.paid,before.hero.paid,skin.choice);
    assert.deepEqual(tower.heroSpellReady,before.heroSpellReady,skin.choice);
    assert.deepEqual(tower.autoModes,before.autoModes,skin.choice);
    assert.equal(tower.manaOffset??0,before.manaOffset??0,skin.choice);
  }
});
test('switching between Sven skins maps variants through the base without duplicate bonuses',()=>{
  const {state,tower}=fixture();tower.hero.ranks={A061:2,A062:3,A063:1};tower.hero.paid=['A061','A063'];
  tower.heroSpellReady={A061:12345678};tower.autoModes={A061:true};
  const before=structuredClone(tower.hero.natural);
  for(const choice of ['S013','S014','S012','S013','default','S014','default']) {
    assert.equal(issue(state,{type:'choose-skin',towerId:900,choice}).ok,true);
    const bonus=choice==='default'?0:40;
    assert.deepEqual(tower.hero.natural,Object.fromEntries(Object.entries(before).map(([k,v])=>[k,v+bonus])));
  }
  assert.deepEqual(tower.hero.ranks,{A061:2,A062:3,A063:1});assert.deepEqual(tower.heroSpellReady,{A061:12345678});
});

test('three real SR cards fund one exchange before 36, a second at 36, and a third at 41',()=>{
  const {state}=fixture();
  state.cards=[0,1,2].map(slot=>({id:901+slot,card:'i551',slot,point:{...state.worker},hp:75,charges:1}));
  assert.equal(issue(state,{type:'exchange-hero',offer:'i549'}).ok,true);
  state.wave=35;assert.equal(issue(state,{type:'exchange-hero',offer:'i548'}).reason,'stock');
  state.wave=36;assert.equal(issue(state,{type:'exchange-hero',offer:'i548'}).ok,true);
  state.wave=40;assert.equal(issue(state,{type:'exchange-hero',offer:'i543'}).reason,'stock');
  state.wave=41;assert.equal(issue(state,{type:'exchange-hero',offer:'i543'}).ok,true);
  assert.deepEqual(state.mallHeroClaims,['i549','i548','i543']);
  assert.deepEqual(state.cards.map(card=>card.card),['i549','i548','i543']);
});

test('Morph strength and Obsidian mana adjustments are reversed by their recorded amounts',()=>{
  for(const [base,choices] of [['H058',['S352','default','S352','default']],['H026',['S292','S646','default','S292','default']]]) {
    const {state,tower}=fixture(base);
    tower.hero.level=20;
    if(base==='H026') tower.hero.ranks.A084=3;
    restoreHeroState(state,false);
    const before=structuredClone(tower);
    for(const choice of choices) assert.equal(issue(state,{type:'choose-skin',towerId:900,choice}).ok,true);
    assert.deepEqual(tower.hero.natural,before.hero.natural);
    assert.equal(tower.manaOffset??0,before.manaOffset??0);
  }
});
