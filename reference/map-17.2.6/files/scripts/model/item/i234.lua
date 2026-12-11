function I234_Acition(unit)
    local point = GetUnitLoc(unit)
    local index = IsInTable(unit, Tower_ALL)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T068', 1, 1,"q027")
    SetUnitUserData(temp, index)  
    IssueTargetOrder( temp, "antimagicshell",unit)
    --DisplayTextToForce(GetPlayersAll(), "进入了魔免")
    --CreateEffByUnit("Abilities\\Spells\\Other\\Incinerate\\FireLordDeathExplode.mdl", defUnit, "head", 1)
end