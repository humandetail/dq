local japi = require "jass.japi"
function H030_Damage(realAtker,attacker, defUnit)
    --衰老下生命汲取
    if(nil ~= realAtker and GetUnitTypeId(attacker) == GetId('q026') and 0 < GetUnitAbilityLevel(defUnit, GetId('B100')))
    then
        japi.EXSetEventDamage(0)
        if(GetUnitTypeId(defUnit) == GetId('mBOS') or IsShopBoss(defUnit))then
            SetRealDamage(realAtker, defUnit, GetUnitState(defUnit, UNIT_STATE_MAX_LIFE) * 0.005)
        else
            if(1 == Game_Mode) then
                SetRealDamage(realAtker, defUnit, GetUnitState(defUnit, UNIT_STATE_MAX_LIFE) * 0.08)
            elseif(2 == Game_Mode) then
                SetRealDamage(realAtker, defUnit, GetUnitState(defUnit, UNIT_STATE_MAX_LIFE) * 0.01)
            else
                SetRealDamage(realAtker, defUnit, GetUnitState(defUnit, UNIT_STATE_MAX_LIFE) * 0.05)
            end
        end
    end
end

function H030_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --衰老自动施法
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A102')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "undivineshield", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --幽冥爆轰自动施法
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A101')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "absorb", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --生命汲取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A103')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A176')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "drain", tarGetUnit )
            return
        else
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
            tarGetUnit = hasMon(unitG)
            if (nil ~= tarGetUnit) then
                OrderToUnit( attacker, "drain", tarGetUnit )
                return
            end
        end
        GroupClear(unitG)
    end
end