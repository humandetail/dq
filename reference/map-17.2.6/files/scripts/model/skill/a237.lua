function A237_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    local defunit
    local tempname = 'T406'
    if(GetUnitTypeId(unit) == GetId('G091')) then
        tempname = 'T428'
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, tempname, 1, 1 )
    SetUnitUserData(temp, index)
    for _ in _loop_() do
        defunit = FirstOfGroup(unitG)
        if (nil == defunit) then break end
        GroupRemoveUnit(unitG, defunit)
        if(IsUnitOwnedByPlayer(defunit, Player(11)) and 0 < GetUnitState(defunit, UNIT_STATE_LIFE)) then
            IssueTargetOrder( temp, "hex", defunit )
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    SetPhyDamagePoint( unit, 0.2, 600, loc_x, loc_y, 1 )
end