local japi = require "jass.japi"
function H045_Damage(realAtker,attacker, defUnit)
   
    if(0 ~= japi.EXGetEventDamageData(2)) then

        --烈焰之拳
        if N142_N147_Get_probability() and
        (0 < GetUnitAbilityLevel(attacker, GetId('N142')) or
        0 < GetUnitAbilityLevel(attacker, GetId('N143')) or
        0 < GetUnitAbilityLevel(attacker, GetId('N144')) or
        0 < GetUnitAbilityLevel(attacker, GetId('N145')) or
        0 < GetUnitAbilityLevel(attacker, GetId('N146')) or
        0 < GetUnitAbilityLevel(attacker, GetId('N147'))) then
            N142_N147_Action()
        end

        --灵魂剥夺
        if N152_Get_probability() and 0 < GetUnitAbilityLevel(attacker, GetId('N152')) 
        then
            N152_Action()
        end
    end
    
end

function H045_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --致命连接
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A173')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "channel", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --混乱之雨
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A175')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "revive", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --剧变
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A174')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "resurrection", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end