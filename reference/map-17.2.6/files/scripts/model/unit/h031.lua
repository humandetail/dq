local japi = require "jass.japi"
function H031_Damage(realAtker,attacker, defUnit)

end

function H031_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --雷云
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A106')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 900, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "absorb", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --雷神之怒
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A107')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "decouple" )
            return
        end
        GroupClear(unitG)
    end
    --弧形闪电
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A104')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 900, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "militia", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
end