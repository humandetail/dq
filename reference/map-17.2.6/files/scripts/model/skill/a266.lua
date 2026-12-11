function A266_Action(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A266'))
    local data1 = GetUnitState(unit, UNIT_STATE_MAX_MANA) + 8
    local data2 =  level * 2 + 18
    --大树给的自然光环加回蓝删了，换成加15%伤害
--[[     if 0 < GetUnitAbilityLevel(unit, GetId('B280')) then
        data2 = math.floor(data2 * 1.2)
    end ]]
    SetUnitState( unit, UNIT_STATE_MAX_MANA, data1)
    SetUnitState( unit, UNIT_STATE_MANA, GetUnitState(unit, UNIT_STATE_MANA) + data2)
end