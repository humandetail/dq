function A104_Action(unit, defUnit)
    local level = GetUnitAbilityLevel(unit, GetId('A104'))
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T146', level, 3 )
    SetUnitUserData(temp, GetUnitUserData(unit))
    IssueTargetOrder( temp, "chainlightning", defUnit )
end