function N142_N147_Action()
    local attacker = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    local level = 0
    if(0 < GetUnitAbilityLevel(attacker, GetId('N142'))) then
        level = 1
    elseif(0 < GetUnitAbilityLevel(attacker, GetId('N143'))) then
        level = 2
    elseif(0 < GetUnitAbilityLevel(attacker, GetId('N144'))) then
        level = 3
    elseif(0 < GetUnitAbilityLevel(attacker, GetId('N145'))) then
        level = 4
    elseif(0 < GetUnitAbilityLevel(attacker, GetId('N146'))) then
        level = 5
    elseif(0 < GetUnitAbilityLevel(attacker, GetId('N147'))) then
        level = 6
    end
    local damage = 500 * level
    SetMagicDamagePoint( attacker,0,300,GetUnitX(defUnit),GetUnitY(defUnit),damage )
    --CreateEffAtLoc("Abilities\\Spells\\Orc\\WarStomp\\WarStompCaster.mdl", GetUnitLoc(defUnit), 0.8, 0.9) 
end

function N142_N147_Get_probability()
    return GetRandomInt(0, 100) < 25
end
