local japi = require "jass.japi"
function H057_Damage(realAtker,attacker, defUnit)
    --巨浪
    if(nil ~= realAtker and GetUnitTypeId(attacker) == GetId('q054'))
    then
        A217_Damage(realAtker, defUnit)
    end
end

function H057_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --巨浪
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A217')))
    then
        OrderToUnit(attacker, "monsoon", defUnit)
        return
    end
    --巨浪A杖
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A218')))
    then
        OrderToUnit(attacker, "monsoon", defUnit)
        return
    end 
    --锚击
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A221')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "evileye" )
            return
        end
        GroupClear(unitG)
    end
    --毁灭
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A222')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "stomp" )
            return
        end
        GroupClear(unitG)
    end
end