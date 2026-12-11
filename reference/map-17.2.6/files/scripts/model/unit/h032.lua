local japi = require "jass.japi"
function H032_Damage(realAtker,attacker, defUnit)

end

function H032_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --酸性毒雾
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A108')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 650, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "absorb", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --化学狂暴
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A110')))
    then
        IssueImmediateOrder( attacker, "metamorphosis" )
        return
    end
end