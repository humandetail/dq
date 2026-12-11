function T034_Action( )
    --激活自动施法
    local skillUnit = GetTriggerUnit()
    UnitRemoveAbility( skillUnit, GetId('T034') )
    UnitAddAbility( skillUnit, GetId('T033') )
end