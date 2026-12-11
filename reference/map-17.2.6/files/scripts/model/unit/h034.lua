local japi = require "jass.japi"
function H034_Damage(realAtker,attacker, defUnit)
    --沸血之矛
    if(0 ~= japi.EXGetEventDamageData(2) and (GetUnitTypeId(attacker) == GetId('H034') or GetUnitTypeId(attacker) == GetId('G103')))
    then
        --DisplayTextToForce(GetPlayersAll(), "攻击")
        A115_Action(attacker,defUnit)
    end
end

function H034_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --牺牲
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A117')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "spiritlink", tarGetUnit )
            return
        else
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
            tarGetUnit = hasMon(unitG)
            if (nil ~= tarGetUnit) then
                OrderToUnit( attacker, "spiritlink", tarGetUnit )
                return
            end
        end
        GroupClear(unitG)
    end
end