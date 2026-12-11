local japi = require "jass.japi"
function n153_Damage(realAtker,attacker,defUnit)
    --直线攻击
    if(0 ~= japi.EXGetEventDamageData(2) and 
    (0 < GetUnitAbilityLevel(attacker, GetId('N017')) or
    0 < GetUnitAbilityLevel(attacker, GetId('N018')) or
    0 < GetUnitAbilityLevel(attacker, GetId('N019')))) then
        N017_19_Action()
    end
end

function n153_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)

end