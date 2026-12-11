local japi = require "jass.japi"
--DisplayTextToForce(GetPlayersAll(), "攻击")
function H014_Damage(realAtker,attacker,defUnit)
    --死亡脉冲
    if(GetUnitTypeId(attacker) == GetId('q003') and 0 == japi.EXGetEventDamageData(2))
    then
        A046_Damage()
    end
end

function H014_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --死亡脉冲
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A046')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 650, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "sacrifice" )
            return
        end
        GroupClear(unitG)
    end
end