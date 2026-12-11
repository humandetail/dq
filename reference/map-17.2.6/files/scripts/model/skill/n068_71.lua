local japi = require "jass.japi"
function N068_71_Action()
    local attacker = GetEventDamageSource()
    local level = 1
    if(0 < GetUnitAbilityLevel(attacker, GetId('N069'))) then
        level = 2
    elseif(0 < GetUnitAbilityLevel(attacker, GetId('N070'))) then
        level = 3
    elseif(0 < GetUnitAbilityLevel(attacker, GetId('N071'))) then
        level = 4
    else
        level = 1
    end
    local damage = 0
    local dmgArea = 0
    local atkCool = GetUnitState(attacker, ConvertUnitState(0x25))
    local atkSpeed = GetUnitState(attacker, ConvertUnitState(0x51))
    local atkMax = GetUnitState(attacker, ConvertUnitState(0x15))
    local atkMin = GetUnitState(attacker, ConvertUnitState(0x14))
    local flag
    if(1 == level) then
        flag = 0.8
    elseif(2 == level) then
        flag = 1.0
    elseif(3 == level) then
        flag = 1.2
    elseif(4 == level) then
        flag = 1.4
    else
        return
    end 
    damage = (atkMax + atkMin) / 2 * flag
    dmgArea = 1 / atkSpeed * atkCool * 260 + 50
    if(1200 < dmgArea) then
        dmgArea = 1200
    end
    SetRealDamagePoint( attacker,0,dmgArea,GetUnitX(attacker),GetUnitY(attacker),damage )
    japi.EXSetEventDamage(0)
end