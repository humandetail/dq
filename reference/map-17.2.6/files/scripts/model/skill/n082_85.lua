function N082_85_Action(skillTarLoc)
    local skillUnit = GetTriggerUnit()
    local point = GetUnitLoc(skillUnit)
    local index = IsInTable(skillUnit, Tower_ALL)
    
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    
    local unitG = CreateGroup()

    local level = 1
    local area = 200
    if(GetSpellAbilityId() == GetId('N083')) then
        level = 2
        area = 300
    elseif(GetSpellAbilityId() == GetId('N084')) then
        level = 3
        area = 400
    elseif(GetSpellAbilityId() == GetId('N085')) then
        level = 4
        area = 500
    end

    GroupEnumUnitsInRange(unitG, loc_x, loc_y, area, null)

    local unit
    local temp
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(skillUnit), point, 0, 'T040', level, 2 )
            SetUnitUserData(temp, index)
            IssueTargetOrder( temp, "creepthunderbolt", unit )
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    RemoveLocation(point)
end