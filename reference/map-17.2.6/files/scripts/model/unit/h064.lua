local japi = require "jass.japi"
function H064_Damage(realAtker,attacker, defUnit)
    --超负荷
    if 0 ~= japi.EXGetEventDamageData(2) then
        if GetUnitAbilityLevel(realAtker, GetId('T416')) > 0 or GetUnitAbilityLevel(realAtker, GetId('T424')) > 0
        then
            A248_damage(realAtker,defUnit)
        end
    end
end

function H064_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --残影
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A247')))
    then
        IssueImmediateOrder( attacker, "fanofknives" )
        return
    end
end