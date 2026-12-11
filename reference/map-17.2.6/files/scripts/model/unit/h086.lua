function H086_Damage(realAtker,attacker, defUnit)

end

function H086_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)

    --活体护甲
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A381')))
    then
        tarGetUnit = A381_tarDefunit[IsInTable(attacker, Tower_ALL)]
        if(nil == tarGetUnit or 0 >= GetUnitState(tarGetUnit, UNIT_STATE_LIFE)) then
            tarGetUnit = attacker
        end
        OrderToUnit( attacker, "ensnareoff" ,tarGetUnit)
        return
    end

    --疯狂生长
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A382')) )
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "eattree" )
            return
        end
        GroupClear(unitG)
    end

end