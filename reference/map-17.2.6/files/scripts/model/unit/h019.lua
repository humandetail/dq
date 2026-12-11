local japi = require "jass.japi"
--DisplayTextToForce(GetPlayersAll(), "攻击")
function H019_Damage(realAtker,attacker,defUnit)
    --巨力挥舞
    if((0 < GetUnitAbilityLevel(attacker, GetId('A062')) or 0 < GetUnitAbilityLevel(attacker, GetId('A121')))  and 0 ~= japi.EXGetEventDamageData(2) )
    then
        A062_Action()
    end

    --神之力量 
    if((0 < GetUnitAbilityLevel(realAtker, GetId('B046')) or 0 < GetUnitAbilityLevel(realAtker, GetId('B129'))) and nil ~= realAtker and false == UnitIsHero(defUnit))
    then
        japi.EXSetEventDamage(japi.GetEventDamage(0) * 1.5)
    end
end

function H019_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --神之力量
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A063')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A118')))
    then
        IssueImmediateOrder( attacker, "roar" )
        return
    end
    --风暴之锤
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A061')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A119')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A128')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 750, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "web", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end