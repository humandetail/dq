local japi = require "jass.japi"
function H038_Damage(realAtker,attacker, defUnit)
    --魔法箭A杖
    if(nil ~= realAtker and GetUnitTypeId(attacker) == GetId('q032'))
    then
        japi.EXSetEventDamage(0)
        A151_A_Damage(realAtker, defUnit)
    end
    if GetUnitTypeId(attacker) == GetId('q148') then
        A152_Damage(realAtker, defUnit)
    end
end

function H038_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --魔法箭
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A151')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 850, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToUnit( attacker, "thunderbolt", tarGetUnit )
            return
        else
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 850, null)
            tarGetUnit = hasMon(unitG)
            if (nil ~= tarGetUnit) then
                targetLoc = GetUnitLoc(tarGetUnit)
                OrderToUnit( attacker, "thunderbolt", tarGetUnit )
                return
            end
        end
        GroupClear(unitG)
    end
    --恐怖波动
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A152')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "resurrection", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end