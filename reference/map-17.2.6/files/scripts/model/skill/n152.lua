function N152_Action()
    local attacker = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    local damage_num = 0.08
    local loc = GetUnitLoc(defUnit)
    local damage = GetUnitState(defUnit, UNIT_STATE_LIFE) * damage_num
    SetMagicDamage( attacker, defUnit, damage )
    CreateEffAtLoc("white-zhiling.mdx", loc, 1, 3)
end

function N152_Get_probability()
    return GetRandomInt(1, 100) < 10
end
