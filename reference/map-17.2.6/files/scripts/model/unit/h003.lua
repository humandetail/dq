
local japi = require "jass.japi"
--DisplayTextToForce(GetPlayersAll(), "攻击")
function H003_Damage(realAtker,attacker,defUnit)
    if nil == realAtker then
        return
    end

    --火焰气息火坑
    if(GetUnitTypeId(attacker) == GetId('q006'))
    then
        A008_Damage(realAtker, defUnit)
    end

    --变龙
    if(0 < GetUnitAbilityLevel(realAtker, GetId('B031'))) then
        local rate_B031 = 1.1
        if(Has_A_Item(realAtker)) then
            rate_B031 = rate_B031 + 0.1
        end

        if(1 == Game_Mode) then
            rate_B031 = rate_B031 + 0.2
        end
        japi.EXSetEventDamage(japi.GetEventDamage(0) * rate_B031)
    end
end

function H003_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --真龙形态
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A010')))
    then
        IssueImmediateOrder( attacker, "metamorphosis" )
        return
    end
    --真龙形态2
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A239')))
    then
        IssueImmediateOrder( attacker, "metamorphosis" )
        return
    end
    --火焰气息
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A008')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "curse", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end