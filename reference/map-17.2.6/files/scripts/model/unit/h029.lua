local japi = require "jass.japi"
function H029_Damage(realAtker,attacker, defUnit)

end

function H029_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --群蛇守卫
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A094')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A095')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A303')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A304')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "ward", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --苍穹震击
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A092')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A302')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 650, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "forkedlightning", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --枷锁
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A093')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "spellstealon")
            return
        end
        GroupClear(unitG)
    end
end