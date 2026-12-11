
function H080_Damage(realAtker,attacker, defUnit)

end

function H080_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)

    --战斗专注
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A355')) )
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "invisibility" )
            return
        end
        GroupClear(unitG)
    end


end