local japi = require "jass.japi"
function H061_Damage(realAtker,attacker, defUnit)
    --死亡一指
    if(GetUnitTypeId(attacker) == GetId('q059'))
    then
        A238_damage(realAtker,attacker,defUnit)
    end
end

function H061_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --穿刺
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A236')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "impale", targetLoc )
            return
        end
        GroupClear(unitG)
    end 
    --妖术
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A237')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "curse", targetLoc )
            return
        end
        GroupClear(unitG)
    end 
    --死亡一指
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A238')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "channel", tarGetUnit )
            return
        else
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
            tarGetUnit = hasMon(unitG)
            if (nil ~= tarGetUnit) then
                OrderToUnit( attacker, "channel", tarGetUnit )
                return
            end
        end
        GroupClear(unitG)
    end
end
