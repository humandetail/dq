function A055_Action( )
    local skillUnit = GetTriggerUnit()
    local index = IsInTable(skillUnit, Tower_ALL)
    local level = GetUnitAbilityLevel(skillUnit, GetId('A055'))
    local point = GetUnitLoc(skillUnit)

    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)

    local unit
    local temp
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(skillUnit), point, 0, 'T052', level, 11 )
            SetUnitUserData(temp, index)
            IssueTargetOrder( temp, "shadowstrike", unit )
            for i = 1, 10 do
                delayTimeRunFunc(SetPhyDamage, i, {skillUnit, unit, level * 100 + 100})
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    RemoveLocation(point)
end