
function H079_Damage(realAtker,attacker, defUnit)

end

function H079_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)

    --肉钩
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A344')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "darkconversion", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --腐烂
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A345')) and GetUnitState(attacker, UNIT_STATE_MAX_LIFE) * 0.5 <=  GetUnitState(attacker, UNIT_STATE_LIFE) )
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "darkportal" )
            return
        end
        GroupClear(unitG)
    end
    --肢解
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A349')) )
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "detectaoe" )
            return
        end
        GroupClear(unitG)
    end

end