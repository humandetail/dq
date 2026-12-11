function i274_Acition(unit)
    local index = GetUnitUserData(unit)
--[[     if(index ==  nil or index == -1) then
        index = GetUnitUserData(unit)
    end ]]
    local point = GetUnitLoc(unit)
    if 0 < GetUnitAbilityLevel(unit, GetId('A225')) then
        UnitAddAbility(unit, GetId("T298"))
    end
    --为了不让放出的分身与真身重合的处理
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), PolarProjectionBJ(point, 100, GetRandomInt(1, 360)), 0, 'T166',1, 1)
    SetUnitUserData(temp, index) 
    IssueTargetOrderById(temp, 852274, unit)
    if 0 < GetUnitAbilityLevel(unit, GetId('A225')) then
        UnitRemoveAbility( unit, GetId('T298') )
    end
end