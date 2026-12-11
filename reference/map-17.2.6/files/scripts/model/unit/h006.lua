
local japi = require "jass.japi"
--DisplayTextToForce(GetPlayersAll(), "攻击")
function H006_Damage(realAtker,attacker,defUnit)
    --激怒
    if(0 < GetUnitAbilityLevel(attacker, GetId('B005')) and 0 ~= japi.EXGetEventDamageData(2))
    then
        A024_Action()
    end
end

function H006_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --激怒
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A024')))
    then
        IssueImmediateOrder( attacker, "berserk" )
        return
    end
end