local japi = require "jass.japi"
function H026_Damage(realAtker,attacker, defUnit)
    --秘法天球
    if(0 < GetUnitAbilityLevel(attacker, GetId('A083')) and 0 ~= japi.EXGetEventDamageData(2) and 0 < GetUnitAbilityLevel(defUnit, GetId('Bpsd')))
    then
    -- DisplayTextToForce(GetPlayersAll(), "智力增加")
        A083_Action(attacker,defUnit)
        A084_Action(attacker)
    end
end

function H026_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --神智之蚀
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A085')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "web", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end