
function H016_Damage(realAtker,attacker,defUnit)

end

function H016_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --月蚀
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A054')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 750, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "tranquility" )
            return
        end
        GroupClear(unitG)
    end
end