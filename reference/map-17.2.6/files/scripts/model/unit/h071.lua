local japi = require 'jass.japi'
function H071_Damage(realAtker,attacker,defUnit)
    if 0 ~= japi.EXGetEventDamageData(2) then
        --时间漫游
        if(A314_Get_probability(attacker) > GetRandomInt(1, 100))then
            A314_Action(realAtker,defUnit)
        end

        --时间漫游马甲
        if(GetUnitTypeId(attacker) == GetId('q096') or GetUnitTypeId(attacker) == GetId('q106'))
        then
            A314_damage(realAtker,attacker,defUnit)
        end

        --时间锁定
        if(A315_Get_probability(attacker) > GetRandomInt(1, 100))then
            A315_Action(realAtker,defUnit)
        end
    end
end

function H071_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --时间结界
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A316')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "clusterrockets", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end