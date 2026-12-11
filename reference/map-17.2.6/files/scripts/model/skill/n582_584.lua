

function N582_584_Action(unit)
    local level = 0
    if 0 < GetUnitAbilityLevel(unit, GetId('N584')) then
        level = 3
    elseif 0 < GetUnitAbilityLevel(unit, GetId('N584')) then
        level = 2
    else
        level = 1
    end
    SetUnitState(unit, UNIT_STATE_LIFE, GetUnitState(unit, UNIT_STATE_MAX_LIFE))
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T254', level, 1 )
    IssueImmediateOrder( temp, "thunderclap")
    CreateEffByUnit("Abilities\\Spells\\Human\\ReviveHuman\\ReviveHuman.mdl", unit, "origin", 2, 1)
    UnitRemoveAbility( unit, GetId('N584'))
    UnitRemoveAbility( unit, GetId('N583'))
    UnitRemoveAbility( unit, GetId('N582'))
end