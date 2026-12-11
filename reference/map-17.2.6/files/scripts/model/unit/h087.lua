local japi = require "jass.japi"
function H087_Damage(realAtker,attacker, defUnit)

    --折射   隐匿
    if  0 ~= japi.EXGetEventDamageData(2) and realAtker == attacker then
        if 0 < GetUnitAbilityLevel(realAtker, GetId('A384')) then
            A384_Attack(realAtker, defUnit, attacker)
        end

        A385_Attack(realAtker, defUnit)
    end

    if GetUnitTypeId(attacker) == GetId('q197') then
        A384_Damage(realAtker, defUnit)
    end

end

function H087_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)



    --折射
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A383')) )
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "eattree" )
            return
        end
        GroupClear(unitG)
    end

    --灵能利刃
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A384')) )
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "detectaoe" )
            return
        end
        GroupClear(unitG)
    end
    --隐匿
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A385')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "web" )
            return
        end
        GroupClear(unitG)
    end

end