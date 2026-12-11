function N017_19_Action()
    local attacker = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    local point = GetUnitLoc(attacker)
    local level = 1
    if(0 < GetUnitAbilityLevel(attacker, GetId('N017'))) then
        level = 1
    elseif(0 < GetUnitAbilityLevel(attacker, GetId('N018'))) then
        level = 2
    else
        level = 3
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(attacker), point, 0, 'T038', level, 0.5 )
    SetUnitUserData(temp, IsInTable(attacker, Tower_ALL))
    IssueTargetOrder( temp, "carrionswarm", defUnit)
end