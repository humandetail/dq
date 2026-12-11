local japi = require "jass.japi"
function H060_Damage(realAtker,attacker, defUnit)

end

function H060_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --火焰风暴
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A233')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "starfall", targetLoc )
            return
        end
        GroupClear(unitG)
    end 
    --怨念深渊
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A234')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "absorb", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end

