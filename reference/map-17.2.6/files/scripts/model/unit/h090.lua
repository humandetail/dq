local japi = require "jass.japi"
function H090_Damage(realAtker,attacker, defUnit)
    A399_Damage(realAtker,defUnit)
    A400_Damage(realAtker,defUnit)
end

function H090_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --幽冥剧毒
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A398')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "manaflareoff", tarGetUnit)
            return
        end
        GroupClear(unitG)
    end
end