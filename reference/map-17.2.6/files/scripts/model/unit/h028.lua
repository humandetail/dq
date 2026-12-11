
function H028_Damage(realAtker,attacker, defUnit)
    --投掷飞镖风遁
    if(GetUnitTypeId(attacker) == GetId('q024') and 0 < GetUnitAbilityLevel(realAtker, GetId('A090')))
    then
        A089_Eff(realAtker,defUnit)
    end
end

function H028_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --投掷飞镖
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A089')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "thunderbolt", tarGetUnit)
            return
        end
        GroupClear(unitG)
    end
end