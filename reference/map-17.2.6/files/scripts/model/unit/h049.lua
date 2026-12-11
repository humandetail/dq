local japi = require "jass.japi"
function H049_Damage(realAtker,attacker, defUnit)
    --灵魂形态
    if(GetUnitTypeId(attacker) == GetId('q062'))
    then
        A191_Damage(realAtker,defUnit)
    end
end

function H049_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --灵魂形态
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A191')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "absorb", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --启明
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A189')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "revive", targetLoc )
            return
        end
        GroupClear(unitG)
    end      
    --查克拉魔法
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A190')))
    then
        tarGetUnit = A190_DefUnit[IsInTable(attacker, Tower_ALL)]
        if(nil == tarGetUnit or 0 >= GetUnitState(tarGetUnit, UNIT_STATE_LIFE)) then
            tarGetUnit = attacker
        end
        OrderToUnit( attacker, "acolyteharvest" ,tarGetUnit)
        return
    end
end