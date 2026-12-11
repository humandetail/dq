function N539_Action(skillUnit)
    local skillUnit = GetTriggerUnit()
    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)
    local unitG = CreateGroup()
    local point = GetUnitLoc(skillUnit)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 5000, null)

    local unit
    local arr = {}
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(false == IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and IsUnitType(unit, UNIT_TYPE_HERO)) then
            arr[#arr + 1] = unit
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    if(0 < #arr) then
        IssueTargetOrder( skillUnit, "ensnare", arr[GetRandomInt( 1, #arr)] )
    end
    
end