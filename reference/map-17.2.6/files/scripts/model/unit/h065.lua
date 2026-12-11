
local japi = require "jass.japi"
function H065_Damage(realAtker,attacker, defUnit)

end

function H065_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --烈火精灵
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A258')) and GetUnitState(attacker, UNIT_STATE_LIFE) > GetUnitState(attacker, UNIT_STATE_MAX_LIFE) * 0.11)
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "absorb", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --烈日炙烤
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A259')) and GetUnitState(attacker, UNIT_STATE_LIFE) >= GetUnitState(attacker, UNIT_STATE_MAX_LIFE) * 0.5)
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "charm", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --超新星
    local index = GetUnitUserData(attacker)
    if((Unit_Ability_Has_Cool_Down(attacker, GetId('A260')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A263'))) and nil == A259_judge[index]) then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "elementalfury" )
            return  
        end
        GroupClear(unitG)
    end
end