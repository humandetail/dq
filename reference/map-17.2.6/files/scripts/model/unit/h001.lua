
local japi = require "jass.japi"
function H001_Damage(realAtker,attacker, defUnit)
    --魂之挽歌
    if(nil ~= realAtker and GetUnitTypeId(attacker) == GetId('q014'))
    then
        A001_Damage(realAtker, defUnit)
    end
end

function H001_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --魂之挽歌
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A001')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "evileye" )
            return
        end
        GroupClear(unitG)
    end
end