
local japi = require "jass.japi"
function H066_Damage(realAtker,attacker, defUnit)
    if nil == realAtker then
        return
    end
    if(isMagicDamage(japi.EXGetEventDamageData(4))) then
        --自然之助
        local index = GetUnitUserData(realAtker)
        if nil ~= A265_Timers[index] then
            local A265_level
            if(GetUnitTypeId(realAtker) == GetId('G093')) then
                A265_level = GetUnitAbilityLevel(realAtker, GetId('A273'))
            else
                A265_level = GetUnitAbilityLevel(realAtker, GetId('A265'))
            end
            japi.EXSetEventDamage(japi.GetEventDamage(0) * ((A265_level + 2) * 0.05 + 1))
           -- DisplayTextToForce(GetPlayersAll(), "紫苑爆发")
        end
    end
    --推进 
    if(0 < GetUnitAbilityLevel(defUnit, GetId('B186')))
    then
        A267_Damage(realAtker, defUnit)
    end
end

function H066_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --自然之助
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A265')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A273'))) then
        IssueImmediateOrder( attacker, "Locustswarm" )
        return  
    end
end