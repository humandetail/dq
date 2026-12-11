local japi = require "jass.japi"
function H046_Damage(realAtker,attacker, defUnit)
    --火猫加成
    if(-1 ~= IsInTable(realAtker, A180_Dur)) then
        if 1 == Game_Mode then
            japi.EXSetEventDamage(japi.GetEventDamage(0) * 2.5)
        else
            japi.EXSetEventDamage(japi.GetEventDamage(0) * 2.7)  
        end
    end
end

function H046_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --炽热锁链
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A178')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "sacrifice" )
            return
        end
        GroupClear(unitG)
    end
    --火焰壁垒
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A179')))
    then
        IssueImmediateOrder( attacker, "fanofknives" )
        return
    end
    --无影拳
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A180')) and -1 == IsInTable(attacker,A180_Dur))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 900, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc(attacker, "cloudoffog", targetLoc)
            return
        end
        GroupClear(unitG)
    end
end