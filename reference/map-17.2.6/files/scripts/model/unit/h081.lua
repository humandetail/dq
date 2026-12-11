local japi = require 'jass.japi'
function H081_Damage(realAtker,attacker, defUnit)
    --食尸鬼平a百分比伤害
    if GetUnitTypeId(attacker) == GetId('H081') and 0 < GetUnitAbilityLevel(attacker, GetId('A361')) and 0 ~= japi.EXGetEventDamageData(2) then
        A361_Atk(attacker, defUnit)
    end
end

function H081_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --狂暴
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A360')) )
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "detectaoe" )
            return
        end
        GroupClear(unitG)
    end
    --撕裂伤口
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A362')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 750, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "tankpilot", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end


end