
function N550_Action_end(unit)
    CreateEffByUnit("Abilities\\Spells\\Human\\Resurrect\\ResurrectTarget.mdl", unit, "origin", 1, 1)
    local life = GetUnitState(unit, UNIT_STATE_LIFE) + GetUnitState(unit, UNIT_STATE_MAX_LIFE) / 4
    if (GetUnitState(unit, UNIT_STATE_MAX_LIFE) < life) then
        life = GetUnitState(unit, UNIT_STATE_MAX_LIFE)
    end
    SetUnitState(unit, UNIT_STATE_LIFE, life)
end