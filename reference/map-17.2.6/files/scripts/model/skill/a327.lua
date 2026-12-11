function A327_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, 'T546', GetUnitAbilityLevel(unit, GetId('A327')), 11, 'q102' )
    SetUnitUserData(temp, index)
    OrderToLoc( temp, "deathanddecay", skillTarLoc )
end