local japi = require "jass.japi"
function H059_Damage(realAtker,attacker, defUnit)
    --荒芜
    if 0 ~= japi.EXGetEventDamageData(2) and 0 < GetUnitAbilityLevel(attacker, GetId('A230')) then
        A230_Attack(realAtker,attacker, defUnit)
    end
    
    --鬼影重重
    if 0 < GetUnitAbilityLevel(realAtker, GetId('A232')) then
        local ratio = A232_Damage_Change(realAtker,attacker,defUnit,japi.GetEventDamage(0))
        --DisplayTextToForce(GetPlayersAll(), "减伤前"..japi.GetEventDamage(0))
        --DisplayTextToForce(GetPlayersAll(), "ratio = "..ratio)
        japi.EXSetEventDamage(ratio * japi.GetEventDamage(0)) 
        --DisplayTextToForce(GetPlayersAll(), "减伤后"..japi.GetEventDamage(0))
    end
end

function H059_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --折射
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A231')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "robogoblin" )
            return
        end
        GroupClear(unitG)
    end   
    --鬼影重重
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A232')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        if 1 == Game_Mode then
            tarGetUnit = hasMon(unitG)
        else
            tarGetUnit = hasHero(unitG)
        end
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "creepheal" )
            return
        end
        GroupClear(unitG)
    end
end