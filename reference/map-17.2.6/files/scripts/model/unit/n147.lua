local japi = require "jass.japi"
function n147_Damage(realAtker,attacker,defUnit)

end

function n147_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --雷霆一击（北极熊）
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N012')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N013')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N014')) or
    Unit_Ability_Has_Cool_Down(attacker, GetId('N015')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "creepthunderclap" )
            return
        end
        GroupClear(unitG)
    end
end