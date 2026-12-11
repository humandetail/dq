function A025_Action( skillUnit, skillType )
    local skillLv = GetUnitAbilityLevel(skillUnit, skillType)
    UnitAddAbility( skillUnit, GetId('T008') )
    SetUnitAbilityLevel(skillUnit, GetId('T008'), skillLv)
end