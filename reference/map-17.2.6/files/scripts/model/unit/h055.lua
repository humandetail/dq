local japi = require "jass.japi"
function H055_Damage(realAtker,attacker, defUnit)
    --麻痹药剂
    if(GetUnitTypeId(attacker) == GetId('q052') and 0 < GetUnitAbilityLevel(realAtker, GetId('A207')))
    then
        A207_Eff(realAtker,defUnit)
    end

    --守卫攻击
    if(A209_DeathGuard(attacker) and 0 ~= japi.EXGetEventDamageData(2))
    then
        A209_danamge(realAtker,defUnit)
    end
end

function H055_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --麻痹药剂
    if(Unit_Ability_Has_Cool_Down(attacker,GetId('A207')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 650, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "chainlightning", tarGetUnit)
            return
        end
        GroupClear(unitG)
    end
    --巫蛊诅咒
    if(Unit_Ability_Has_Cool_Down(attacker,GetId('A208')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 750, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "blizzard", tarGetUnit)
            return
        end
        GroupClear(unitG)
    end
    --死亡守卫
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A209')))
    then
        IssueImmediateOrder( attacker, "spiritwolf" )
        return
    end
end