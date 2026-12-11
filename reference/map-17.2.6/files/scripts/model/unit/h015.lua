function H015_Damage(realAtker,attacker,defUnit)
    --先知神杖
    if(nil ~= realAtker and GetUnitTypeId(attacker) == GetId('q023') and Has_A_Item(realAtker) and nil ~= defUnit) then
        A051_A_Kill_Event(realAtker, GetUnitLoc(defUnit))
    end
end

function H015_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --自然之力
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A049')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A130')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A271')))
    then
        IssueImmediateOrder( attacker, "spiritwolf" )
        return
    end
    --自然之怒
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A051')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "defend", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
end