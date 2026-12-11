local japi = require "jass.japi"
function n183_Damage(realAtker,attacker,defUnit)
    --闪电攻击
    if(0 ~= japi.EXGetEventDamageData(2) and N058_60_Get_probability() and
    (0 < GetUnitAbilityLevel(attacker, GetId('N058')) or
    0 < GetUnitAbilityLevel(attacker, GetId('N059')) or
    0 < GetUnitAbilityLevel(attacker, GetId('N060')))) then
        N058_60_Action()
    end
end

function n183_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --闪电攻击（雷霆蜥蜴）
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N063')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N062')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N061')))
    then
        IssueImmediateOrder( attacker, "berserk" )
        return
    end
end