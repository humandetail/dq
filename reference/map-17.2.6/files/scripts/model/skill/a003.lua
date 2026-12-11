function A003_Study(skillUnit)
    if 0 < GetUnitAbilityLevel(skillUnit, GetId('T577')) then
        return
    end
    UnitAddAbility(skillUnit, GetId("T577"))
    UnitMakeAbilityPermanent(skillUnit, true, GetId("T577"))
end