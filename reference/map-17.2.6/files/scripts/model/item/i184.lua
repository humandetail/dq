local japi = require "jass.japi"
function i184_Action(realAtker)
    local damageFlag = 1
    if(nil ~= HasItem(realAtker, GetId('i184'))) then
        damageFlag = 1.35
    elseif(nil ~= HasItem(realAtker, GetId('i183'))) then
        damageFlag = 1.27
    elseif(nil ~= HasItem(realAtker, GetId('i182'))) then
        damageFlag = 1.22
    elseif(nil ~= HasItem(realAtker, GetId('i181'))) then
        damageFlag = 1.17
    elseif(nil ~= HasItem(realAtker, GetId('i180'))) then
        damageFlag = 1.12
    elseif(nil ~= HasItem(realAtker, GetId('i179'))) then
        damageFlag = 1.07
    end
    local damage = japi.GetEventDamage(0)
    japi.EXSetEventDamage(damage * damageFlag)
end