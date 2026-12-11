local japi = require "jass.japi"
function H027_Damage(realAtker,attacker, defUnit)

end

function H027_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --战争践踏（半人马）
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N006')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "stomp" )
            return
        end
        GroupClear(unitG)
    end
    --战争践踏（半人马酋长）自动施法
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A086')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "thunderclap")
            return
        end
        GroupClear(unitG)
    end
    --双刃剑自动施法
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A087')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "militia", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --坚毅不屈自动施法 荆棘光环
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A088')))
    then
        IssueImmediateOrder( attacker, "berserk")
        return
    end
end