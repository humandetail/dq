local japi = require "jass.japi"
function H036_Damage(realAtker,attacker, defUnit)
    --缠绕  
    if( (1 == GetUnitAbilityLevel(attacker, GetId('N136')) or 1 == GetUnitAbilityLevel(attacker, GetId('N137'))) and 0 ~= japi.EXGetEventDamageData(2) and 0 >= GetUnitAbilityLevel(defUnit, GetId('B136'))) then
        N136_Action(attacker)
    end
            
end

function H036_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --狂猛
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A126')))
    then
        IssueImmediateOrder( attacker, "berserk")
        return
    end
    --野蛮咆哮
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N140')) or Unit_Ability_Has_Cool_Down(attacker, GetId('N141')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 450, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "stomp" )
            return
        end
        GroupClear(unitG)
    end
end