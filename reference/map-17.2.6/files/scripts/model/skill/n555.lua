function N555_Action( unit )
    local temp = CreateUnit(GetOwningPlayer(unit), GetId('b115'), GetUnitX(unit) + GetRandomInt( 1, 1400) - 700, GetUnitY(unit) + GetRandomInt( 1, 1400) - 700, 0)
    UnitApplyTimedLife(temp, GetId("BHwe"), 40)
    CreateDamageTrig(temp, -1)
    AddArrAny(mon_arr, temp)
end