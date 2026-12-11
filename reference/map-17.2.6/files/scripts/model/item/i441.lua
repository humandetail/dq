
function i441_Action(unit, defUnit) 
    local index = GetUnitUserData(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, "T784", 1, 2, 'q144' )
    SetUnitUserData(temp, index)
    IssueTargetOrder( temp, "chainlightning", defUnit )
end

function i441_Damage(attacker, defUnit)
    local index = GetUnitUserData(attacker)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(attacker), GetUnitLoc(attacker), 0, "T785", 1, 1)
    IssueTargetOrder( temp, "thunderbolt", defUnit )
    CreateEffByUnit("i100.MDX", defUnit, "origin", 2,2)
end