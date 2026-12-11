local japi = require 'jass.japi'
function H070_Damage(realAtker,attacker, defUnit)
    if(0 < GetUnitAbilityLevel(realAtker, GetId('A311')))then
        A311_Action(realAtker,defUnit)
    end
end

function H070_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --绝杀秘技
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A313')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "roar" )
            return
        end
        GroupClear(unitG)
    end
end