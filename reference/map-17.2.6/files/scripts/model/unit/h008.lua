function H008_Damage(realAtker,attacker,defUnit)
    
end

function H008_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --撕裂大地
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A028')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "absorb", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --闪电风暴
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A029')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "chainlightning", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
end