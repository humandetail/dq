function A022_Action( )
    local unit = GetAttacker()
    local index = IsInTable(unit, Tower_ALL)
    local point = GetUnitLoc(unit)
    
    local skillName = "T007"

    if(GetUnitTypeId(unit) == GetId('G106')) then
        skillName = "T401"
    end

    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, skillName, GetUnitAbilityLevel(unit, GetId('A022')), 0.5 )
    RemoveLocation(point)
    SetUnitUserData(temp, index)
    IssueImmediateOrder( temp, "bloodlustoff" )
    IssueTargetOrder( temp, "bloodlust", unit )
end

function A022_Get_probability()
    local unit = GetAttacker()
    if(0 < GetUnitAbilityLevel(unit, GetId('B003')) and Has_A_Item(unit) == false)
    then
        return 0
    end
    local level = GetUnitAbilityLevel(unit, GetId('A022'))
    if(1 == level)
    then
        return 6
    elseif(2 == level)
    then
        return 8
    elseif(3 == level)
    then
        return 10
    elseif(4 == level)
    then
        return 12
    elseif(5 == level)
    then
        return 14
    elseif(6 == level)
    then
        return 17
    else
        return 0
    end
end