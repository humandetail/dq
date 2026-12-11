local japi = require "jass.japi"
function H048_Damage(realAtker,attacker, defUnit)
    --震荡波马甲
    if(nil ~= realAtker and GetUnitTypeId(attacker) == GetId('q041'))
    then
        A186_Damage(realAtker, defUnit)
    end
end

function H048_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --震荡波
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A186')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "revive", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --两极反转
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A188')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "darkritual")
            return
        end
        GroupClear(unitG)
    end
    --授予力量
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A187')))
    then
        tarGetUnit = A187_tarDefunit[GetUnitUserData(attacker)]
        if(nil == tarGetUnit or 0 >= GetUnitState(tarGetUnit, UNIT_STATE_LIFE)) then
            tarGetUnit = attacker
        end
        OrderToUnit( attacker, "creepheal" ,tarGetUnit)
        return
    end
end