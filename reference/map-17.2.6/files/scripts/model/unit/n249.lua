local japi = require "jass.japi"
function n249_Damage(realAtker,attacker,defUnit)

end

function n249_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --震荡波（萨特）
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N111')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N112')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N113')) or
    Unit_Ability_Has_Cool_Down(attacker, GetId('N114')) or
    Unit_Ability_Has_Cool_Down(attacker, GetId('N115')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "shockwave", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --净化（萨特）
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N116')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "purge", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
end