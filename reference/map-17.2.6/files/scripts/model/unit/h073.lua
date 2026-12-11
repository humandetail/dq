local japi = require 'jass.japi'
function H073_Damage(realAtker,attacker, defUnit)

end

function H073_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --秘法箭
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A320')))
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
    --上古封印
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A321')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToUnit( attacker, "soulburn", tarGetUnit )
            return
        else
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
            tarGetUnit = hasMon(unitG)
            if (nil ~= tarGetUnit) then
                targetLoc = GetUnitLoc(tarGetUnit)
                OrderToUnit( attacker, "soulburn", tarGetUnit )
                return
            end
        end
        GroupClear(unitG)
    end
    --神秘之耀
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A322')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "incineratearrowon", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end