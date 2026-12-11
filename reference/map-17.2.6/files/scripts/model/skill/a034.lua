function A034_Action( )
    local unit = GetTriggerUnit()
    local point = GetUnitLoc(unit)
    local skillName = 'T011'
    local scale = 1
    if(GetUnitTypeId(unit) == GetId('G046')) then
        skillName = 'T103'
        scale = 1.6
    elseif(GetUnitTypeId(unit) == GetId('G098')) then
        skillName = 'T475'
        scale = 1.6
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, skillName, GetUnitAbilityLevel(unit, GetId('A034')), 1.0 )
    SetUnitScale(temp, scale, scale, scale)
    SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
    IssueTargetOrder( temp, "thunderbolt", GetSpellTargetUnit())
end