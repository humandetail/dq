local japi = require "jass.japi"
function H089_Damage(realAtker,attacker, defUnit)
    if GetUnitTypeId(attacker) == GetId('q147') then
        A392_Damage(realAtker,defUnit)
    end
end

function H089_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    local flag = false
    --回音重击
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A390')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "clusterrockets" )
            flag = true
        end
        GroupClear(unitG)
    end
    if flag then return end
    --裂地者
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A392')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1200, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "requestsacrifice", targetLoc )
            flag = true
        end
        GroupClear(unitG)
    end
    if flag then return end
    --先祖之魂
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A393')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1200, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "cloudoffog", targetLoc )
        end
        GroupClear(unitG)
    end
end