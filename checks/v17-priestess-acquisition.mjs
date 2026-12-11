import {newMatch,enqueue,drain,inspectBuildPlacement} from '../src/game/m2/match.ts';
import {map} from '../src/game/m2/map.ts';

export function priestessScenario(kind,skin){
 let run,seed;
 for(seed=1;seed<=200;seed++){const next=newMatch('priestess-'+kind+'-'+skin,seed);if(next.openingCandidates.includes('i603')){run=next;break;}}
 if(!run)throw Error('No legal opening');
 const inputs=[];
 const advance=time=>{run.clock.targetUs=time;while(drain(run,10000)==='pending'){}};
 const issue=action=>{const id='priestess-'+inputs.length,atUs=run.queue.nowUs,goldBefore=run.gold;enqueue(run,{id,matchId:run.matchId,action});advance(run.queue.nowUs+1);for(let n=0;!run.commandResults[id]&&n<600;n++)advance(run.queue.nowUs+100000);const result=run.commandResults[id];if(!result?.ok)throw Error(JSON.stringify({action,result}));inputs.push({atUs,action,result,goldBefore,goldAfter:run.gold});return result;};
 issue({type:'use-item',itemId:run.inventory.find(i=>i.itemId==='i004').id});
 const choice=issue({type:'choose-opening',card:'i603'});
 const point={x:-2528,y:288};if(!inspectBuildPlacement(run,{type:'build-card',cardId:choice.createdId,point}).ok)throw Error('No legal placement');
 const built=issue({type:'build-card',cardId:choice.createdId,point});advance(run.queue.nowUs+1000000);
 const tower=run.structures.find(t=>t.id===built.createdId);
 const book=issue({type:'buy-book',bookId:'i127'});issue({type:'use-book',itemId:book.createdId,towerId:tower.id});
 for(const skillId of ['A289','A290','A291']){issue({type:'learn-skill',towerId:tower.id,skillId});issue({type:'set-auto-mode',towerId:tower.id,key:skillId,enabled:false});}
 if(skin)issue({type:'choose-skin',towerId:tower.id,choice:'S494'});
 if(kind==='stars'){
  for(let n=0;n<180&&!run.enemies.some(e=>e.hp>0&&(e.x-tower.x)**2+(e.y-tower.y)**2<=600**2);n++)advance(run.queue.nowUs+1000000);
  if(!run.enemies.some(e=>e.hp>0&&(e.x-tower.x)**2+(e.y-tower.y)**2<=600**2))throw Error('No natural star target');
 }
 const skillId=kind==='stars'?'A289':kind==='leap'?'A290':'A291';issue({type:'cast-hero',towerId:tower.id,skillId});
 advance(run.queue.pending.find(e=>e.payload.type==='hero-spell').dueUs);
 advance(run.queue.nowUs+(kind==='stars'?250000:kind==='leap'?200000:kind==='moon'?5000000:12000000));
 const inspect=()=>({kind,skin,seed,normalAcquisitionAcceptance:true,controlledHero:false,towerId:tower.id,templateId:tower.templateId,
  atUs:run.queue.nowUs,gold:run.gold,hero:structuredClone(tower.hero),auras:tower.priestessAuras??null,buffs:tower.priestessBuffs??null,leap:tower.priestessLeap??null,
  stars:run.queue.pending.filter(e=>e.payload.type.startsWith('priestess-star')).map(e=>({dueUs:e.dueUs,payload:e.payload})),inputs});
 return {run,proof:structuredClone(inspect())};
}
