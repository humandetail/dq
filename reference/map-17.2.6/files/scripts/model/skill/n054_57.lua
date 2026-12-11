function N054_57_Action()
    local attacker = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    local level = 1
    if(0 < GetUnitAbilityLevel(attacker, GetId('N055'))) then
        level = 2
    elseif(0 < GetUnitAbilityLevel(attacker, GetId('N056'))) then
        level = 3
    elseif(0 < GetUnitAbilityLevel(attacker, GetId('N057'))) then
        level = 4
    else
        level = 1
    end
    local damage = 0
    if(1 == level) then
        damage = 800
    elseif(2 == level) then
        damage = 1200
    elseif(3 == level) then
        damage = 1800
    elseif(4 == level) then
        damage = 4000
    else
        return
    end
    SetPhyDamagePoint( attacker,0,500,GetUnitX(defUnit),GetUnitY(defUnit),damage )
    CreateEffAtLoc("Abilities\\Spells\\Human\\Thunderclap\\ThunderClapCaster.mdl", GetUnitLoc(defUnit), 0.8, 1.4)
end

function N054_57_Get_probability()
    return GetRandomInt(0, 100) < 15
end