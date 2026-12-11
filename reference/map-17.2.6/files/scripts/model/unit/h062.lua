local japi = require "jass.japi"
function H062_Damage(realAtker,attacker, defUnit)
    if 0 ~= japi.EXGetEventDamageData(2) then
        --强化图腾
        if GetUnitAbilityLevel(attacker, GetId('B177')) > 0 or GetUnitAbilityLevel(attacker, GetId('B222')) > 0
        then
            A164_T322_Action(attacker)
        end
    end
end

function H062_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --强化图腾
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A241')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "roar" )
            return
        end
        GroupClear(unitG)
    end
    --强化图腾皮肤
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A252')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "roar" )
            return
        end
        GroupClear(unitG)
    end
    --回音击
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A243')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "fanofknives" )
            return
        end
        GroupClear(unitG)
    end
end