
local japi = require "jass.japi"
--DisplayTextToForce(GetPlayersAll(), "攻击")
function H007_Damage(realAtker,attacker,defUnit)
    --突破防御
    if(0 < GetUnitAbilityLevel(attacker, GetId('A026')) and 0 ~= japi.EXGetEventDamageData(2))
    then
        A026_Action()
    end

    --恩赐解脱
    if(6 == GetUnitAbilityLevel(attacker, GetId('A027')) 
    and 0 ~= japi.EXGetEventDamageData(2)
    and A027_Get_probability(attacker)
    and GetUnitTypeId(defUnit) ~= GetId('m999')
    and GetUnitTypeId(defUnit) ~= GetId('m998')
    and 2 ~= Game_Mode)
    then
        A027_Action(attacker)
    end
end

function H007_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)

end