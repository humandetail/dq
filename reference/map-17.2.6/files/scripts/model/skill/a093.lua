function A093_Action(unit)
    local tempArr = {}
    local temp
    local count = 0
    --local maxCount = 2
    local level = GetUnitAbilityLevel(unit, GetId('A093'))
--[[     if(1 == level) then
        maxCount = 2
    elseif(2 == level) then
        maxCount = 3
    elseif(3 == level) then
        maxCount = 4
    elseif(4 == level) then
        maxCount = 5
    elseif(5 == level) then
        maxCount = 6
    elseif(6 == level) then
        maxCount = 7
    else
        return
    end ]]
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1200, null)
    local tarUnit 
    for _ in _loop_() do
  --[[       if(maxCount <= count) then
            break
        end ]]
        tarUnit = FirstOfGroup(unitG)
        if (nil == tarUnit) then 
            break
        end
        if (IsUnitOwnedByPlayer(tarUnit, Player(11)) and 0 < GetUnitState(tarUnit, UNIT_STATE_LIFE) and -1 == IsInTable(tarUnit, tempArr)) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T093', level, 4)
            AddArrAny(tempArr, tarUnit)
            SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
            IssueTargetOrder( temp, "magicleash", tarUnit )
            --count = count + 1
        end
        GroupRemoveUnit(unitG, tarUnit)
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end