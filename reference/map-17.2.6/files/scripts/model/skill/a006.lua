function A006_Action( skillUnit, skillType )
    local skillLv = GetUnitAbilityLevel(skillUnit, skillType)
    UnitAddAbility( skillUnit, GetId('T002') )
    SetUnitAbilityLevel(skillUnit, GetId('T002'), skillLv) 
end