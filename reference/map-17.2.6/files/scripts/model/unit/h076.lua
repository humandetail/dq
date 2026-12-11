local japi = require 'jass.japi'
function H076_Damage(realAtker,attacker, defUnit)

end

function H076_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --乱流
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A334')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A357')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 750, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "tankpilot", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --磁场
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A335')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A358')))
    then
        targetLoc = A335_Tar_DefUnit[IsInTable(attacker, Tower_ALL)]
        if(nil == targetLoc) then
            targetLoc = GetUnitLoc(attacker)
        end
        OrderToLoc( attacker, "invisibility", targetLoc )
        return
    end
    --风暴双雄
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A336')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A359')) ) then
        IssueImmediateOrder( attacker, "summongrizzly" )
        return
    end
end