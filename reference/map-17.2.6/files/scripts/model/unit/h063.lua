
local japi = require "jass.japi"
function H063_Damage(realAtker,attacker, defUnit)
    --爆头
    if(0 < GetUnitAbilityLevel(attacker, GetId('A244')) and 0 ~= japi.EXGetEventDamageData(2) and A244_Get_probability())
    then
        A244_Action()
    end

    --暗杀
    if(GetUnitTypeId(attacker) == GetId('q069'))
    then
        A246_damage(realAtker,defUnit)
    end
end

function H063_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A246')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 2000, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "thunderbolt", tarGetUnit )
            return
        else
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 2000, null)
            tarGetUnit = hasMon(unitG)
            if (nil ~= tarGetUnit) then
                OrderToUnit( attacker, "thunderbolt", tarGetUnit )
                return
            end
        end
        GroupClear(unitG)
    end
end