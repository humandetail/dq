local japi = require 'jass.japi'
function H069_Damage(realAtker,attacker, defUnit)

end

function H069_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --群星坠落
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A289')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "fanofknives" )
            return
        end
        GroupClear(unitG)
    end
    --跳跃
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A290')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "charm" )
            return
        end
        GroupClear(unitG)
    end
    --月之暗面
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A291')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "acidbomb" )
            return
        end
        GroupClear(unitG)
    end
end