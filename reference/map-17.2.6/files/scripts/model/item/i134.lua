local japi = require "jass.japi"
function i134_Action()
    local damage = japi.GetEventDamage(0)
    japi.EXSetEventDamage(damage * 1.32)
end

function i134_Skill()
    local unit = GetTriggerUnit()
    local mana = GetUnitState(unit, UNIT_STATE_MANA) / 1.5
    if(0 >= mana) then
        return
    end
    SetMagicDamagePoint( unit,0,900,GetUnitX(unit),GetUnitY(unit),mana )
    if(true == TxShow) then
        CreateEffAtLoc("Frost_Nova_1.mdx", GetUnitLoc(unit), 0.5, 2)
    end
end

function i134_Get_probability(  )
    return GetRandomInt(0, 100) < 50
end