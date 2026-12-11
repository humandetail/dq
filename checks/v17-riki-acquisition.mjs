import {map} from '../src/game/m2/map.ts';
import {newMatch,enqueue,drain,inspectBuildPlacement} from '../src/game/m2/match.ts';

export function rikiScenario(kind,skin){
 let run,seed;
 for(seed=1;seed<=200;seed++){const next=newMatch('riki-'+kind+'-'+skin,seed);if(next.openingCandidates.includes('i604')){run=next;break;}}
 if(!run)throw Error('No legal opening');
 const inputs=[];
 const advance=time=>{run.clock.targetUs=time;while(drain(run,10000)==='pending'){}};
 const issue=action=>{const id='riki-'+inputs.length,atUs=run.queue.nowUs,goldBefore=run.gold;enqueue(run,{id,matchId:run.matchId,action});advance(run.queue.nowUs+1);for(let n=0;!run.commandResults[id]&&n<600;n++)advance(run.queue.nowUs+100000);const result=run.commandResults[id];if(!result?.ok)throw Error(JSON.stringify({action,result}));inputs.push({atUs,action,result,goldBefore,goldAfter:run.gold});return result;};
 issue({type:'use-item',itemId:run.inventory.find(i=>i.itemId==='i004').id});const choice=issue({type:'choose-opening',card:'i604'});
 const point={x:-2528,y:288};if(!inspectBuildPlacement(run,{type:'build-card',cardId:choice.createdId,point}).ok)throw Error('No legal placement');
 const built=issue({type:'build-card',cardId:choice.createdId,point});advance(run.queue.nowUs+1000000);const tower=run.structures.find(t=>t.id===built.createdId);
 const book=issue({type:'buy-book',bookId:'i127'});issue({type:'use-book',itemId:book.createdId,towerId:tower.id});
 for(const skillId of ['A312','A312','A312','A311','A313'])issue({type:'learn-skill',towerId:tower.id,skillId});
 issue({type:'set-auto-mode',towerId:tower.id,key:'A313',enabled:false});if(skin)issue({type:'choose-skin',towerId:tower.id,choice:'S496'});
 if(kind==='many-effects')run.enemies=Array.from({length:70},(_,i)=>({x:tower.x+300+i%10,y:tower.y+Math.floor(i/10),id:10000+i,unitId:'m001',layer:'ground',hp:1e8,maxHp:1e8,mana:0,armor:0,points:1,speed:0,radius:2,initialOverlaps:[],abilities:[],wave:1,previousWaypoint:null,waypoint:map.entryWaypoint}));
 if(kind==='tricks'){
  for(let n=0;n<1440&&!run.enemies.some(e=>e.hp>0&&(e.x-tower.x)**2+(e.y-tower.y)**2<=600**2);n++)advance(run.queue.nowUs+125000);
  if(!run.enemies.some(e=>e.hp>0&&(e.x-tower.x)**2+(e.y-tower.y)**2<=600**2))throw Error('No natural Tricks target');
 }
 if(kind!=='passive'){
  issue({type:'cast-hero',towerId:tower.id,skillId:'A313'});advance(run.queue.pending.find(e=>e.payload.type==='hero-spell').dueUs);advance(run.queue.nowUs+50000);
 }
 return {run,proof:structuredClone({kind,skin,seed,towerId:tower.id,templateId:tower.templateId,atUs:run.queue.nowUs,gold:run.gold,hero:tower.hero,
  tricks:tower.rikiTricks??null,clouds:run.battleAnimations?.filter(f=>f.unitId==='riki-cloud'||f.unitId==='riki-cloud-skin')??[],
  effectCount:run.battleAnimations?.length??0,normalAcquisitionAcceptance:true,controlledHero:false,controlledTargets:kind==='many-effects',inputs})};
}
