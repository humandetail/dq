local japi = require "jass.japi"
function i119_Action(realAtker)
    local damage = japi.GetEventDamage(0)
    --japi.EXSetEventDamage(damage * 1.07)
    --DisplayTextToForce(GetPlayersAll(), "伤害增加")
    local damageFlag = 1
    local randomFlag = 0
    if(nil ~= HasItem(realAtker, GetId('i161'))) then
        damageFlag = 2.0
        randomFlag = 25
    else
        damageFlag = 1.4
        randomFlag = 10
    end
    if(randomFlag > GetRandomInt( 1, 100 )) then
        japi.EXSetEventDamage(damage * damageFlag)
        CreateTextTagByUnit("法术暴击", 0.025, GetTriggerUnit())
    end
end