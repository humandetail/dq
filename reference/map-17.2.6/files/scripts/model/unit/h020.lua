local japi = require "jass.japi"
function H020_Damage(realAtker,attacker, defUnit)

    --吸魂巫术
    if(nil ~= realAtker and GetUnitTypeId(attacker) == GetId('q013'))
    then
        --DisplayTextToForce(GetPlayersAll(), "攻击1")
        A065_Action(realAtker)
    end

    --驱使恶灵
    if(GetUnitTypeId(attacker) == GetId('q011') or GetUnitTypeId(attacker) == GetId('q012'))
    then
        --DisplayTextToForce(GetPlayersAll(), "攻击2")
        A066_Damage(attacker, defUnit)
    end
end

function H020_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --驱使恶灵
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A066')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "robogoblin" )
            return
        end
        GroupClear(unitG)
    end
    --地穴虫群
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A064')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 750, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "carrionswarm", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --吸魂巫术
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A065')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "burrow", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end