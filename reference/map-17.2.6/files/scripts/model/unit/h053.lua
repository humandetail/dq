local japi = require "jass.japi"
function H053_Damage(realAtker,attacker, defUnit)

end

function H053_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --真空
    if(Unit_Ability_Has_Cool_Down(attacker,GetId('A201')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 750, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "whirlwind", tarGetUnit)
            return
        end
        GroupClear(unitG)
    end
    --离子外壳
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A202')))
    then
        tarGetUnit = A202_Tar_Unit[GetUnitUserData(attacker)]
        if(nil == tarGetUnit or 0 >= GetUnitState(tarGetUnit, UNIT_STATE_LIFE)) then
            tarGetUnit = attacker
        end
        OrderToUnit( attacker, "thunderbolt" ,tarGetUnit)
        return
    end
    --复制
    if(Unit_Ability_Has_Cool_Down(attacker,GetId('A203')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "curse", tarGetUnit)
            return
        end
        GroupClear(unitG)
    end
end