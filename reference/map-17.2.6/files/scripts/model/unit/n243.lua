local japi = require "jass.japi"
function n243_Damage(realAtker,attacker,defUnit)

end

function n243_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --冲击波（巨虾）
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N110')) or
    Unit_Ability_Has_Cool_Down(attacker, GetId('N109')) or
    Unit_Ability_Has_Cool_Down(attacker, GetId('N108')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "carrionswarm", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
end