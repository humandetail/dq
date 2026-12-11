function A245_study(unit)
    local add = 100
    if 1 == GetUnitAbilityLevel(unit,GetId('A245')) then
        add = 300
        UnitAddAbility(unit,GetId("T590"))
        UnitMakeAbilityPermanent( unit, true, GetId("T590") )
    else
        IncUnitAbilityLevel( unit, GetId("T590") )
    end
    SetUnitState( unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) + add )
    SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) + add)
end