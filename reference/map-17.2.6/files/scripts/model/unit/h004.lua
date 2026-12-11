
local japi = require "jass.japi"
--DisplayTextToForce(GetPlayersAll(), "攻击")
function H004_Damage(realAtker,attacker,defUnit)
    if nil == realAtker then
        return
    end

    --冰女A杖
    if 0 < GetUnitAbilityLevel(attacker, GetId('T004')) or 0 < GetUnitAbilityLevel(attacker, GetId('T600')) and Has_A_Item(realAtker)
    then
        A016_AAA(realAtker,defUnit)
    end
end

function H004_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --极寒领域
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A016')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 900, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            IssueImmediateOrder( attacker, "wispharvest" )
            return
        end
        GroupClear(unitG)
    end
    --冰封禁制
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A017')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            IssueImmediateOrder( attacker, "stomp" )
            return
        end
        GroupClear(unitG)
    end
end