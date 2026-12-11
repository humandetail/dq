function A391_Study(skillUnit)
    local skillLv = GetUnitAbilityLevel(skillUnit, GetId('A391'))
    if 0 >= GetUnitAbilityLevel(skillUnit, GetId('T596')) then
        UnitAddAbility(skillUnit,GetId("T596"))
        UnitMakeAbilityPermanent( skillUnit, true, GetId("T596"))
    end
    SetUnitAbilityLevel(skillUnit, GetId("T596"),skillLv)


    local temp = A393_TempArr[index]
    if (GetUnitTypeId(unit) == GetId('H089') or GetUnitTypeId(unit) == GetId('G336')) and temp then
        SetUnitAbilityLevel(temp, GetId("T596"),skillLv)
    end
end