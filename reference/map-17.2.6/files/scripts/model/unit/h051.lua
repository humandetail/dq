local japi = require "jass.japi"
function H051_Damage(realAtker,attacker, defUnit)
    --矮人直升机高射火炮触发所有技能特效
    if 0 ~= japi.EXGetEventDamageData(2) and false == IsUnitIllusion(attacker) and 
      (0 < GetUnitAbilityLevel(attacker, GetId('T217')) or 0 < GetUnitAbilityLevel(attacker, GetId('T227')) or 0 < GetUnitAbilityLevel(attacker, GetId('T399'))) then
        Item_Attack_Special(attacker, defUnit)
    end
end

function H051_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --火箭弹幕
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A195')))
    then
        IssueImmediateOrder( attacker, "channel" )
        return
    end
    --高射火炮
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A196')))
    then
        IssueImmediateOrder( attacker, "berserk" )
        return
    end
    --召唤飞弹
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A197')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "blizzard", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end