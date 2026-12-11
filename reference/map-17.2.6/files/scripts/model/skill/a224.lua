local japi = require "jass.japi"
--变体攻击
function A224_Action(unit,defUnit)
    local index = GetUnitUserData(unit)
    local str = GetHeroStr(unit,true)
    local agi = GetHeroAgi(unit,true) 
    --用于比较力量敏捷的值，不用于伤害
    local skillLv  = GetUnitAbilityLevel(unit, GetId('A224')) 
    --系数：0.3+技能等级*0.2
    local once = 0.3 + skillLv * 0.2
    --力量与敏捷比例
    local rate = str/agi
    --比例最高4
    if(rate > 4) then 
        rate = 4
    end
    -- 晕眩时间 0 - 5.5 秒 和力量和敏捷比值相关
    local dizzyTime = 0.1 + once * rate  
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, "T286", skillLv, 1,"q056")
    --单位正常时间
    japi.EXSetAbilityDataReal(japi.EXGetUnitAbility(temp, GetId("T286")), 1, 102, dizzyTime)
    --英雄只有0.7
    japi.EXSetAbilityDataReal(japi.EXGetUnitAbility(temp, GetId("T286")), 1, 103, dizzyTime * 0.7)
    SetUnitUserData(temp, index)
    IssueTargetOrder( temp, "thunderbolt", defUnit )
end

function A224_Damage(attacker, defUnit)
    local str = GetHeroStr(attacker,true)
    local agi = GetHeroAgi(attacker,true)
    --这里为了方便算用敏捷和力量的比值
    local skillLv = GetUnitAbilityLevel(attacker, GetId('A224'))
    -- DisplayTextToForce(GetPlayersAll(), skillLv)
    local limit = skillLv * 3 + 3
    --敏捷与力量比例
    local rate = agi/str
    if(rate > limit) then
        rate = limit
    end
    --附带目标生命值伤害
    local curLife = GetUnitState(defUnit, UNIT_STATE_LIFE)
    local lifeDamage = curLife * rate * 0.01
    --特殊BOSS只有0.3
    if(2 == Game_Mode or IsShopBoss(defUnit) or GetUnitTypeId(defUnit) == GetId('mBOS')) then
        lifeDamage = 0.3 * lifeDamage
    end
    --伤害为敏捷 * rate + 技能等级 * 300 + 被击者的当前生命值rate倍
    local damage = agi * rate + (skillLv * 300) + lifeDamage
    SetMagicDamage(attacker,defUnit,damage)
 end
