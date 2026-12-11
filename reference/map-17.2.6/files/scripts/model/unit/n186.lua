local japi = require "jass.japi"
function n186_Damage(realAtker,attacker,defUnit)
    --蓄力粉碎
    if(0 ~= japi.EXGetEventDamageData(2) and
    (0 < GetUnitAbilityLevel(attacker, GetId('N068')) or
    0 < GetUnitAbilityLevel(attacker, GetId('N069')) or
    0 < GetUnitAbilityLevel(attacker, GetId('N070')) or
    0 < GetUnitAbilityLevel(attacker, GetId('N071')))) then
        N068_71_Action()
    end
end

function n186_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)

end