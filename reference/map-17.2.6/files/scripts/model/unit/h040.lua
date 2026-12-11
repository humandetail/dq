local japi = require "jass.japi"
function H040_Damage(realAtker,attacker, defUnit)
    if(0 ~= japi.EXGetEventDamageData(2) and 0 < GetUnitAbilityLevel(attacker, GetId('A158')) and 0 < GetUnitState(defUnit, UNIT_STATE_MANA))
    then
        --法力反制
        if(0 < GetUnitAbilityLevel(attacker, GetId('A159')))
        then
            A159_Action(realAtker,defUnit,attacker)
        end

        --法力损毁
        A158_Action(realAtker,defUnit,attacker)
    end
end

function H040_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --法力虚空
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A160')) and GetUnitState(defUnit, UNIT_STATE_LIFE) > 0 and nil ~= defUnit and GetUnitState(defUnit, UNIT_STATE_MANA)/GetUnitState(defUnit, UNIT_STATE_MAX_MANA) < 0.5)
    then
        OrderToUnit( attacker, "thunderbolt", defUnit )
        return
    end
end