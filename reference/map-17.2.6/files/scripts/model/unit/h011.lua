local japi = require "jass.japi"
--DisplayTextToForce(GetPlayersAll(), "攻击")
function H011_Damage(realAtker,attacker,defUnit)
    if 0 ~= japi.EXGetEventDamageData(2) 
    then
        --能量转换
        if(0 < GetUnitAbilityLevel(attacker, GetId('A038')) and false == IsUnitIllusion(attacker))
        then
            A038_Action(attacker)
        end
        --暗影之舞
        if(0 < GetUnitAbilityLevel(attacker, GetId('A039')))
        then
            A039_Action(attacker)
        end
    end    
end

function H011_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --黑暗契约
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A037')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "berserk" )
            return
        end
        GroupClear(unitG)
    end
end