local japi = require 'jass.japi'
function H083_Damage(realAtker,attacker, defUnit)
        --烈焰破击灼烧伤害
        if GetUnitTypeId(attacker) == GetId('q200') then
            A368_Damage(realAtker, defUnit, japi.GetEventDamage(0))
        end
end


function H083_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)

    --粘性燃油
    if Unit_Ability_Has_Cool_Down(attacker, GetId('A368')) 
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "flamestrike", targetLoc )
            return
        end
        GroupClear(unitG)
    end

       --烈焰破击
       if Unit_Ability_Has_Cool_Down(attacker, GetId('A369')) 
       then
           GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
           tarGetUnit = hasMon(unitG)
           if (nil ~= tarGetUnit) then
               targetLoc = GetUnitLoc(tarGetUnit)
               OrderToLoc( attacker, "coupleinstant", targetLoc )
               return
           end
           GroupClear(unitG)
       end 

    --火焰飞行
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A370')) )
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "creepthunderbolt" )
            return
        end
        GroupClear(unitG)
    end


end