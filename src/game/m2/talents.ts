import source from "../../../docs/rules/worker-talents.json" with { type: "json" };
import parameters from "../v17/spell-parameters.json" with { type: "json" };

const names = ["卡片置换", "英雄无敌", "宝箱许愿", "财源滚滚", "卡片合成", "幸运机会", "神兵天降", "潜能爆发"];
export const talentChoices = Object.entries(source.selection.choiceMap).map(([choice, id], index) => ({
  choice, id, name: names[index],
}));
talentChoices.push({choice:"W010",id:"W020",name:"醍醐灌顶"},{choice:"W011",id:"W021",name:"命运抽卡"});
export const promotionWaves = source.selection.promotionWaves;
export const talentRules = new Map<string, {
  cooldown?: number[];
  heroDamageFactor?: number[];
  goldPerMonsterKill?: number[];
  rarityIntervals?: number[][];
  boxIds?: string[];
  keyIds?: string[];
}>(source.records.map(record => [record.id, record.rules]));
talentRules.set("W020", {cooldown:[150,120,90,60,30]});
talentRules.set("W021", {cooldown:[200,200,200,200,200]});
for (const [id,rule] of talentRules) {
  const current=(parameters as Record<string,{cooldown?:number[]}>)[id]?.cooldown;
  if (current) talentRules.set(id,{...rule,cooldown:current});
}
