function i272_Acition(unit)
    local index = GetUnitUserData(unit)
--[[     if(index ==  nil or index == -1) then
        index = GetUnitUserData(unit)
    end ]]
    local point = GetUnitLoc(unit)
    if 0 < GetUnitAbilityLevel(unit, GetId('A225')) then
        UnitAddAbility(unit, GetId("T298"))
    end
    --为了不让放出的分身与真身重合的处理
    local position1 = GetRandomInt(1, 360)
    local position2 = position1 - 60
    if(0 > position2)then
        position2 = position2 + 120
    end
    local temp1 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), PolarProjectionBJ(point, 100, position1), 0, 'T165',1, 1)
    SetUnitUserData(temp1, index) 
    IssueTargetOrderById(temp1, 852274, unit)
    local temp2 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), PolarProjectionBJ(point, 100, position2), 0, 'T165',1, 1)
    SetUnitUserData(temp2, index) 
    IssueTargetOrderById(temp2, 852274, unit)
    if 0 < GetUnitAbilityLevel(unit, GetId('A225')) then
        UnitRemoveAbility( unit, GetId('T298') )
    end
end