local japi = require "jass.japi"
--DisplayTextToForce(GetPlayersAll(), "攻击")
function H017_Damage(realAtker,attacker,defUnit)
    --反击螺旋
    if(0 < GetUnitAbilityLevel(attacker, GetId('A056')) and 0 ~= japi.EXGetEventDamageData(2) and A056_Get_probability())
    then
        A056_Action(attacker)
    end
end

function H017_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --狂战士的怒吼
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A055')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 550, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "stomp" )
            return
        end
        GroupClear(unitG)
    end
    --反击螺旋
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A056')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 650, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "robogoblin")
            return
        end
        GroupClear(unitG)
    end
    --淘汰之刃
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A057')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 550, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "militia", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
end