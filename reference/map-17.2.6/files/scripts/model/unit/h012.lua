function H012_Damage(realAtker,attacker,defUnit)
end

function H012_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --死亡契约
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A042')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
        tarGetUnit = hasNor(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "deathpact", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --扫射
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A041')))
    then
        IssueImmediateOrder( attacker, "berserk" )
        return
    end
end