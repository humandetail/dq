
function H078_Damage(realAtker,attacker, defUnit)
    --超声冲击波伤害
    if GetUnitTypeId(attacker) == GetId('q109') then
        A342_Damage(attacker, defUnit)
    end
end

function H078_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)

    --暗影突袭
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A343')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "polymorph", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --痛苦尖叫
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A341')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A386')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "fanofknives" )
            return
        end
        GroupClear(unitG)
    end
    --超声冲击波
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A342')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "carrionswarm", targetLoc )
            return
        end
        GroupClear(unitG)
    end

end