local japi = require "jass.japi"
function A021_Action(realAtker )
    local damage = japi.GetEventDamage(0)
    japi.EXSetEventDamage(damage * A021_GetTimes(realAtker))
end

function A021_GetTimes(realAtker)
    local level = GetUnitAbilityLevel(realAtker, GetId('A021'))
    if(1 == level)
    then
        return 1.12
    elseif(2 == level)
    then
        return 1.15
    elseif(3 == level)
    then
        return 1.20
    elseif(4 == level)
    then
        return 1.25
    elseif(5 == level)
    then
        return 1.32
    elseif(6 == level)
    then
        return 1.40
    else
        return 0
    end
end