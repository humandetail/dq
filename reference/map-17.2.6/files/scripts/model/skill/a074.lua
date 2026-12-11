function A074_Action(unit, skillType,skillTarLoc)
    local skillLv = GetUnitAbilityLevel(unit, skillType)
    local point = GetUnitLoc(unit)
    local index = IsInTable(unit, Tower_ALL)
    local lifeTime = 6
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T064', skillLv, lifeTime)
    SetUnitUserData(temp, index)  
    IssuePointOrderLoc( temp, "stampede", skillTarLoc )
end