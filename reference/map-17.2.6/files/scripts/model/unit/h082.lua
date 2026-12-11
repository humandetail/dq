local japi = require "jass.japi"
function H082_Damage(realAtker,attacker, defUnit)
    if 0 ~= japi.EXGetEventDamageData(2) then
        A364_Atk(realAtker, defUnit)
    end
end

function H082_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)

    --寒霜之足
    if Unit_Ability_Has_Cool_Down(attacker, GetId('A363')) 
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "healon", targetLoc )
            return
        end
        GroupClear(unitG)
    end

    --极寒之触
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A364')) )
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "detectaoe" )
            return
        end
        GroupClear(unitG)
    end

    --冰晶爆轰
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A367')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "darkconversion", targetLoc )
            return
        end
        GroupClear(unitG)
    end

end