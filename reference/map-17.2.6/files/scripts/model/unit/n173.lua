local japi = require "jass.japi"
function n173_Damage(realAtker,attacker,defUnit)

end

function n173_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --黑暗剑雨（狂暴洗劫者）
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N045')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N046')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N047')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "stampede", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --灵兽（狂暴洗劫者）
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N041')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N042')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N043')) or
    Unit_Ability_Has_Cool_Down(attacker, GetId('N044')))
    then
        IssueImmediateOrder( attacker, "spiritwolf" )
        return
    end
end