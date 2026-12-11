local japi = require "jass.japi"
function n177_Damage(realAtker,attacker,defUnit)
    --雷霆战斧
    if(0 ~= japi.EXGetEventDamageData(2) and N054_57_Get_probability() and
    (0 < GetUnitAbilityLevel(attacker, GetId('N054')) or
    0 < GetUnitAbilityLevel(attacker, GetId('N055')) or
    0 < GetUnitAbilityLevel(attacker, GetId('N056')) or
    0 < GetUnitAbilityLevel(attacker, GetId('N057')))) then
        N054_57_Action()
    end
end

function n177_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)

end