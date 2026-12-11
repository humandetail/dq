function i202_Skill()
    local skillUnit = GetTriggerUnit()
    local point = GetUnitLoc(skillUnit)
    
    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)

    local unit
    local temp
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(skillUnit), point, 0, 'T049', 1, 1 )
            SetUnitUserData(temp, GetUnitUserData(skillUnit))
            IssueTargetOrder( temp, "hex", unit )
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    SetPhyDamagePoint( skillUnit, 0.2, 700, loc_x, loc_y, 1 )
    RemoveLocation(point)
end

function i202_Get_probability(  )
    return GetRandomInt(0, 100) < 50
end