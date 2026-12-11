local japi = require "jass.japi"
function H037_Damage(realAtker,attacker, defUnit)

end

function H037_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --强攻
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A133')))
    then
        tarGetUnit = A133_tarDefunit[IsInTable(attacker, Tower_ALL)]
        if(nil == tarGetUnit or 0 >= GetUnitState(tarGetUnit, UNIT_STATE_LIFE)) then
            tarGetUnit = attacker
        end
        OrderToUnit( attacker, "creepheal" ,tarGetUnit)
        return
    end
    --压倒性优势
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A132')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "blizzard", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --决斗
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A134')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "tornado" , tarGetUnit)
            return
        end
        GroupClear(unitG)
    end
end