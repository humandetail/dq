function H013_Damage(realAtker,attacker,defUnit)

end

function H013_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --剑刃风暴
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A043')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "berserk" )
            return
        end
        GroupClear(unitG)
    end

    --无敌斩
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A045')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "battlestations", tarGetUnit)
            return
        end
        GroupClear(unitG)
    end
end