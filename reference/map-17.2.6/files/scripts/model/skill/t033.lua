function T033_Action( )
    --关闭自动施法
    local skillUnit = GetTriggerUnit()
    UnitRemoveAbility( skillUnit, GetId('T033') )
    UnitAddAbility( skillUnit, GetId('T034') )
end