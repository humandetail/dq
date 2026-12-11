local japi = require "jass.japi"
function n168_Damage(realAtker,attacker,defUnit)

end

function n168_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --冲击波（丛林捕食者）
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N033')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N034')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N035')) or
    Unit_Ability_Has_Cool_Down(attacker, GetId('N036')) or
    Unit_Ability_Has_Cool_Down(attacker, GetId('N037')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "carrionswarm", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --恐怖嚎叫（丛林捕食者）
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N038')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N039')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N040')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "howlofterror" )
            return
        end
        GroupClear(unitG)
    end
end