function A051_Action(unit, defUnit)
    local level = GetUnitAbilityLevel(unit, GetId('A051'))
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T088', level, 10, 'q023' )
    SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
    IssueTargetOrder( temp, "chainlightning", defUnit )
end

function A051_A_Kill_Event(unit, point)
    local randomInt = GetRandomInt(1, 100)
    if(30 < randomInt) then
        return
    end
    local level = GetUnitAbilityLevel(unit, GetId('A049'))
    local unitIDArr = {"b119", "b120", "b121"}
    if(GetUnitTypeId(unit) == GetId('G055')) then
        unitIDArr = {"b147", "b148", "b149"}
        level = GetUnitAbilityLevel(unit, GetId('A130'))
    end
    if(GetUnitTypeId(unit) == GetId('G092')) then
        unitIDArr = {"b192", "b193", "b194"}
        level = GetUnitAbilityLevel(unit, GetId('A271'))
    end
    if(0 == level) then
        return
    end
    local unitID = ""
    if(1 == level or 2 == level) then
        unitID = unitIDArr[1]
    elseif(3 == level or 4 == level) then
        unitID = unitIDArr[2]
    elseif(5 == level or 6 == level) then
        unitID = unitIDArr[3]
    end
    if("" == unitID) then
        return
    end

    local temp = CreateUnitAtLoc(GetOwningPlayer(unit), GetId(unitID), point, 270)
    --生存几秒
    UnitApplyTimedLife(temp, GetId("BHwe"), 10)
    UnitBeComeEventHandler(unit, temp)
end