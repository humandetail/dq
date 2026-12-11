function H023_Damage(realAtker,attacker, defUnit)
    --激光
    if(GetUnitTypeId(attacker) == GetId('q016'))
    then
        A073_Damage(realAtker,defUnit)
    end
end

function H023_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --激光
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A073')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "chainlightning", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --进击的机械
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A074')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "carrionswarm", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --再装填
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A075')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "evileye" )
            return
        end
        GroupClear(unitG)
    end
end