local japi = require "jass.japi"
--DisplayTextToForce(GetPlayersAll(), "攻击")
function H010_Damage(realAtker,attacker,defUnit)
    --冥火暴击
    if(0 < GetUnitAbilityLevel(defUnit, GetId('B009')) and 0 < GetUnitAbilityLevel(attacker, GetId('A034')))
    then
        japi.EXSetEventDamage(japi.GetEventDamage(0) * 1.3)
    end

    --邪盅能量
    if(0 < GetUnitAbilityLevel(attacker, GetId('A036')) and 0 ~= japi.EXGetEventDamageData(2))
    then
        A036_Action()
    end
end

function H010_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --冥火暴击
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A034')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "tornado", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
end