function A321_Action(unit,defUnit)
    local index = GetUnitUserData(unit)
    local temp
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, GetUnitX(unit), GetUnitY(unit), 700, null)
    local mon
    for _ in _loop_() do
        mon = FirstOfGroup(unitG)
        if (nil == mon) then break end
        GroupRemoveUnit(unitG, mon)
        if(IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE) and mon ~= defUnit) then 
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'A321', GetUnitAbilityLevel(unit, GetId('A321')), 1.5, 'q098' )
            SetUnitUserData(temp, index)
            OrderToUnit( temp, "soulburn", mon)
            break
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG) 
end