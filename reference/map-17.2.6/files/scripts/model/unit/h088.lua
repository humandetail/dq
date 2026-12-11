function H088_Damage(realAtker,attacker, defUnit)

end

function H088_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)

    --死亡缠绕
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A394')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc(attacker, "requestsacrifice", targetLoc )
            return
        end
        GroupClear(unitG)
    end

    --无光之盾
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A395')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "roar" )
        end
        GroupClear(unitG)
    end

end