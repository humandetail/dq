local japi = require "jass.japi"
function i263_Action1(realAtker, defUnit)
    if(nil == defUnit) then
        return
    end
    local damage = japi.GetEventDamage(0)
    damage = damage * 1.18
    japi.EXSetEventDamage(damage)
    SetRealDamage(realAtker, defUnit, damage * 0.15)
end

function i263_Action2(defUnit)
    if(nil == defUnit) then
        return
    end
    local damage = japi.GetEventDamage(0)
    damage = damage * 1.18
    if(20 < GetRandomInt(0, 100)) then
        japi.EXSetEventDamage(damage)
        return
    end
    japi.EXSetEventDamage(damage * 2.2)
    if(true == TxShow)then
        --CreateEffByUnit("AZ_JianCi.mdx", defUnit,"origin", 1, 1)
        CreateEffByUnit("T338.mdx", defUnit,"origin", 1, 1)
    end
end