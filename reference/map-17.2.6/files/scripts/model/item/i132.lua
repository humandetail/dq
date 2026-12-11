local japi = require "jass.japi"
function i132_Action()
    local damage = japi.GetEventDamage(0)
    japi.EXSetEventDamage(damage * 1.25)
end

function i132_Skill(attacker, defUnit)
    local atkMax = GetUnitState(attacker, ConvertUnitState(0x15))
    local atkMin = GetUnitState(attacker, ConvertUnitState(0x14))
    local maxHP = GetUnitState(attacker, UNIT_STATE_MAX_LIFE)
    local damage = (atkMax + atkMin) * 1.8 + 0.25 * maxHP
    if(0 >= damage) then
        return
    end
    local effLoc = GetUnitLoc(defUnit)
    if(0 < GetUnitAbilityLevel(attacker, GetId('B060')) and false == Has_A_Item(attacker))
    then
        damage = A163_Debuff_Dur(attacker,damage)
    end
    -- DisplayTextToForce(GetPlayersAll(), "A163_Dur"..  damage)
    SetPhyDamagePoint( attacker,0,460,GetLocationX(effLoc),GetLocationY(effLoc),damage ) 
    if(true == TxShow) then
        CreateEffAtLoc("Cleave_Cast_Base_Purple.mdx", effLoc, 0.5, 3.6)
    end
end

function i132_Get_probability(  )
    return GetRandomInt(0, 100) < 20
end