local japi = require "jass.japi"
function H052_Damage(realAtker,attacker, defUnit)
--[[     --冰霜魔盾
    if(GetUnitTypeId(attacker) == GetId('q045'))
    then
        damage = japi.GetEventDamage(0)
        local speed = GetUnitMoveSpeed(defUnit)
        damage = damage - speed
        if(500 > damage)then
            damage = 500
        end
        --DisplayTextToForce(GetPlayersAll(), "速度"..speed)
        --DisplayTextToForce(GetPlayersAll(), "伤害"..damage)
        japi.EXSetEventDamage(damage)
    end ]]

    --连环霜冻  
    if(GetUnitTypeId(attacker) == GetId('q046') and 0 < GetUnitAbilityLevel(realAtker, GetId('A200')))
    then
        A200_Eff(realAtker,defUnit)
    end
end

function H052_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --霜冻新星
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A198')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "frostnova", tarGetUnit )
            return
        else
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
            tarGetUnit = hasMon(unitG)
            if (nil ~= tarGetUnit) then
                OrderToUnit( attacker, "frostnova", tarGetUnit )
                return
            end
        end
        GroupClear(unitG)
    end
    --冰霜魔盾
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A199')))
    then
        tarGetUnit = A199_Tar_DefUnit[IsInTable(attacker, Tower_ALL)]
        if(nil == tarGetUnit or 0 >= GetUnitState(tarGetUnit, UNIT_STATE_LIFE)) then
            tarGetUnit = attacker
        end
        OrderToUnit( attacker, "frostarmor" ,tarGetUnit)
        return
    end
    --连环霜冻
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A200')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "sleep", tarGetUnit)
            return
        end
        GroupClear(unitG)
    end
end