local japi = require "jass.japi"
function H025_Damage(realAtker,attacker, defUnit)
    if(0 ~= japi.EXGetEventDamageData(2) and (GetUnitAbilityLevel(attacker, GetId('T082')) > 0 or GetUnitAbilityLevel(attacker, GetId('T427')) > 0) ) 
    then
        A081_Action(attacker, defUnit)
    end

    --幽灵船
    if(nil ~= realAtker and GetUnitTypeId(attacker) == GetId('q022'))
    then
        A082_Damage(realAtker, defUnit)
    end
end

function H025_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --洪流
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A080')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "unburrow", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --幽灵船
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A082')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "revive", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end