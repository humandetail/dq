function A326_Action(unit,defUnit)
    local index = GetUnitUserData(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(defUnit), 0, 'T545', GetUnitAbilityLevel(unit, GetId('A326')), 2, 'q101' )
    SetUnitUserData(temp, index)
    IssueImmediateOrder( temp, "lavamonster" )
    UnitKillUnit(unit, defUnit)
end