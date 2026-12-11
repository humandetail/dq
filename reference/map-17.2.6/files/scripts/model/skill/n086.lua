function N086_Action(  )
    local attacker = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    local damage = GetUnitState(attacker, UNIT_STATE_MAX_LIFE)
    SetRealDamagePoint( attacker,0,600,GetUnitX(defUnit),GetUnitY(defUnit),damage )
    CreateEffAtLoc("Abilities\\Spells\\Orc\\WarStomp\\WarStompCaster.mdl", GetUnitLoc(defUnit), 0.8, 1.8)
end

function N086_Get_probability()
    return GetRandomInt(0, 100) < 12
end