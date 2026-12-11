local japi = require "jass.japi"
function H039_Damage(realAtker,attacker, defUnit)
    --[[     --虚妄之诺伤害积累，放在所有计算之后
    if(0 < GetUnitAbilityLevel(defUnit, GetId('T168'))) then
        A157_Add_Damage(defUnit,japi.GetEventDamage(0))
    end ]]
end

function H039_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --虚妄之诺
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A157')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "creepheal", tarGetUnit )
            return
        else
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
            tarGetUnit = hasMon(unitG)
            if (nil ~= tarGetUnit) then
                OrderToUnit( attacker, "creepheal", tarGetUnit )
                return
            end
        end
        GroupClear(unitG)
    end
    --命运敕令
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A156')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "entanglingroots", tarGetUnit )
            return
        else
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
            tarGetUnit = hasMon(unitG)
            if (nil ~= tarGetUnit) then
                OrderToUnit( attacker, "entanglingroots", tarGetUnit )
                return
            end
        end
        GroupClear(unitG)
    end
    --涤罪之焰
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A155')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "tornado", tarGetUnit )
            return
        else
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
            tarGetUnit = hasMon(unitG)
            if (nil ~= tarGetUnit) then
                OrderToUnit( attacker, "tornado", tarGetUnit )
                return
            end
        end
        GroupClear(unitG)
    end
end