local japi = require "jass.japi"
function H050_Damage(realAtker,attacker, defUnit)
    --夜魔夜晚加成
    if IsYeMoNightBuff(realAtker)then
        if 1 == Game_Mode then
            japi.EXSetEventDamage(japi.GetEventDamage(0) * 2.5)
        else
            japi.EXSetEventDamage(japi.GetEventDamage(0) * 1.8)  
        end
    end
end

function H050_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --虚空
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A192')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "thunderbolt", tarGetUnit )
            return
        else
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
            tarGetUnit = hasMon(unitG)
            if (nil ~= tarGetUnit) then
                OrderToUnit( attacker, "thunderbolt", tarGetUnit )
                return
            end
        end
        GroupClear(unitG)
    end
    --黑暗飞升
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A194')) and false == IsYeMoNightBuff(attacker))
    then
        IssueImmediateOrder( attacker, "channel")
        return
    end
end