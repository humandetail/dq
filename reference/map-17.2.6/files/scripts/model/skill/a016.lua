function A016_Action( )
    local unit = GetTriggerUnit()
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    local skill_name = "T004"
    if(GetUnitTypeId(unit) == GetId('G304')) then
        skill_name = "T600"
        CreateEffAtLoc("T600.mdx", point, 8, 1.2) 
        local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, skill_name, GetUnitAbilityLevel(unit, GetId('A016')), 8 ,"q015")
        RemoveLocation(point)
        SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
        point = GetUnitLoc(unit)
        IssuePointOrderLoc( temp, "blizzard", point)
        RemoveLocation(point)

        point = GetUnitLoc(unit)
        temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T006', GetUnitAbilityLevel(unit, GetId('A016')), 8 )
        RemoveLocation(point)
        SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
        return
    end
    
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, skill_name, GetUnitAbilityLevel(unit, GetId('A016')), 8 ,"q015")
    RemoveLocation(point)
    SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
    point = GetUnitLoc(unit)
    IssuePointOrderLoc( temp, "blizzard", point)
    RemoveLocation(point)

    point = GetUnitLoc(unit)
    temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T005', GetUnitAbilityLevel(unit, GetId('A016')), 8 )
    RemoveLocation(point)
    SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
    point = GetUnitLoc(unit)
    IssuePointOrderLoc( temp, "blizzard", point)
    RemoveLocation(point)

    point = GetUnitLoc(unit)
    temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T006', GetUnitAbilityLevel(unit, GetId('A016')), 8 )
    RemoveLocation(point)
    SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
end

--冰女A杖
function A016_AAA( Unit,defUnit)
    local randomFlag = 35
    if(randomFlag < GetRandomInt( 1, 100 )) then
        return
    end
    local point = GetUnitLoc(defUnit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(Unit), point, 0, 'T063', 1, 1 )
    SetUnitUserData(temp, IsInTable(Unit, Tower_ALL)) 
    IssueTargetOrder( temp, "thunderbolt", defUnit )
end

