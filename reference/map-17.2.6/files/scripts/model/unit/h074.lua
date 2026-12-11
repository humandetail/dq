local japi = require 'jass.japi'
function H074_Damage(realAtker,attacker, defUnit)

end

function H074_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --掘地穿刺
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A323')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "unwindwalk", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --沙尘暴
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A324')))
    then
        IssueImmediateOrder( attacker, "unsubmerge" )
        return
    end
    --地震
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A325')))
    then
        IssueImmediateOrder( attacker, "unstoneform" )
        return
    end
end