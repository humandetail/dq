function A175_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local Abilitylv = GetUnitAbilityLevel(unit, GetId('A175'))
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, 'T189', Abilitylv, 2 )
    SetUnitUserData(temp, index)
    IssuePointOrderLoc(temp,"dreadlordinferno", skillTarLoc)
    if(Has_A_Item(unit)) then
        local temp2 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, 'T189', Abilitylv, 2)
        SetUnitUserData(temp2, index)
        IssuePointOrderLoc(temp2,"dreadlordinferno", skillTarLoc)
    end
end
