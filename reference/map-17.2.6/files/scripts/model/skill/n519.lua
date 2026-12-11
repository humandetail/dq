function N519_Action(  )
    local defUnit = GetTriggerUnit()
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)

    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(false == IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and 0 >= GetUnitAbilityLevel(unit, GetId('B023'))) then
            IssueTargetOrder( defUnit, "innerfire", unit )
            break
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end