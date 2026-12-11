local japi = require "jass.japi"
function A036_Action(  )
    local damage = japi.GetEventDamage(0)
    local attacker = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    local HeroStr = GetHeroStr(attacker, true)
    local level = GetUnitAbilityLevel(attacker, GetId('A036'))
    local flag = 0
    if(1 == level) then
        flag = 2
    elseif (2 == level) then
        flag = 2.5
    elseif (3 == level) then
        flag = 3
    elseif (4 == level) then
        flag = 3.5
    elseif (5 == level) then
        flag = 4
    elseif (6 == level) then
        flag = 5
    else    
        flag = 0
    end
    if(0 == flag) then
        return
    end
    local power = A036_CheckA035(attacker)
    local effName = "Abilities\\Spells\\Undead\\RaiseSkeletonWarrior\\RaiseSkeleton.mdl"
    local scale = 1
    if(GetUnitTypeId(attacker) == GetId('G046')) then
        effName = "AZ_qiliu03.MDX"
        scale = 1
    elseif(GetUnitTypeId(attacker) == GetId('G098')) then
        effName = "Hero_SkeletonKing_N3S_T_Caster.MDX"
        scale = 3
    end
    --japi.EXSetEventDamage(damage + HeroStr * flag)
    local newDamage = HeroStr * flag * power
    if(IsUnitIllusion(attacker)) then
        newDamage = newDamage * 0.2
    end
    SetPhyDamage( attacker, defUnit, newDamage )
    if(true == TxShow) then
        CreateEffByUnit(effName, GetTriggerUnit(), "origin", 0.3, scale)
    end
end

function A036_CheckA035(attacker)
    local level = GetUnitAbilityLevel(attacker, GetId('A035'))
    if(0 >= level) then
        return 1
    end
    local probability = 0
    local power = 1
    if(1 == level) then
        probability = 10
        power = 1.5
    elseif(2 == level) then
        probability = 12
        power = 2
    elseif(3 == level) then
        probability = 14
        power = 2.5
    elseif(4 == level) then
        probability = 16
        power = 3
    elseif(5 == level) then
        probability = 18
        power = 4.5
    elseif(6 == level) then
        probability = 21
        power = 5
    end
    local random = GetRandomInt( 1, 100 )
    if(probability > random) then
        return power
    end
    return 1
end