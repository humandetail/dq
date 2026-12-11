
local japi = require "jass.japi"
--DisplayTextToForce(GetPlayersAll(), "攻击")
function H005_Damage(realAtker,attacker,defUnit)
    if nil == realAtker then
        return
    end

    --法术爆发
    if(GetUnitAbilityLevel(realAtker, GetId('A021')) > 0 and isMagicDamage(japi.EXGetEventDamageData(4)))
    then
        A021_Action(realAtker)
    end
end

function H005_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --龙破斩
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A019')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A278')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A402')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "shockwave", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --神灭斩
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A020')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A279')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToUnit( attacker, "chainlightning", tarGetUnit )
            return
        else
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
            tarGetUnit = hasMon(unitG)
            if (nil ~= tarGetUnit) then
                targetLoc = GetUnitLoc(tarGetUnit)
                OrderToUnit( attacker, "chainlightning", tarGetUnit )
                return
            end
        end
        GroupClear(unitG)
    end
end