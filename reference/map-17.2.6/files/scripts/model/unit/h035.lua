local japi = require "jass.japi"
function H035_Damage(realAtker,attacker, defUnit)
    --灵魂之矛
    if(GetUnitTypeId(attacker) == GetId('q029') and (0 < GetUnitAbilityLevel(realAtker, GetId('A122')) or 0 < GetUnitAbilityLevel(realAtker, GetId('A254'))) )
    then
        A122_Eff(realAtker,defUnit)
    end

    --并列
    if((0 < GetUnitAbilityLevel(attacker, GetId('A123')) or 0 < GetUnitAbilityLevel(attacker, GetId('A255'))) and 0 ~= japi.EXGetEventDamageData(2))
    then
        A123_Attack(attacker,defUnit)
    end
end

function H035_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --灵魂之矛
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A122')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 850, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "acidbomb", tarGetUnit)
            return
        end
        GroupClear(unitG)
    end
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A254')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 850, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "acidbomb", tarGetUnit)
            return
        end
        GroupClear(unitG)
    end
end