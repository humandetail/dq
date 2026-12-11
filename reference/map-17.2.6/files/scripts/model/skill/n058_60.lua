function N058_60_Action()
    local attacker = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    local point = GetUnitLoc(attacker)
    local level = 0
    if(0 < GetUnitAbilityLevel(attacker, GetId('N058'))) then
        level = 1
    elseif(0 < GetUnitAbilityLevel(attacker, GetId('N059'))) then
        level = 2
    elseif(0 < GetUnitAbilityLevel(attacker, GetId('N060'))) then
        level = 3
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(attacker), point, 0, 'T039', level, 0.5 )
    SetUnitUserData(temp, IsInTable(attacker, Tower_ALL))
    IssueTargetOrder( temp, "chainlightning", defUnit)
end

function N058_60_Get_probability()
    return GetRandomInt(0, 100) < 20
end