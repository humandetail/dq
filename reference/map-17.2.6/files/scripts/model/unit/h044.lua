local japi = require "jass.japi"
function H044_Damage(realAtker,attacker, defUnit)
    --冰火交加减速
    if(GetUnitTypeId(attacker) == GetId('q038')) then
        A170_Damage(realAtker, defUnit)
    end
end

function H044_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --冰火交加
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A170')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 900, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "curse", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --烈焰焚身
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A172')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 900, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "revive", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --冰封路径
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A171')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 900, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "absorb", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end