
function H018_Damage(realAtker,attacker,defUnit)
end

function H018_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --火焰爆轰
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A058')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 750, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "thunderbolt", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
end