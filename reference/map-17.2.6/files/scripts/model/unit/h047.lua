local japi = require "jass.japi"
function H047_Damage(realAtker,attacker, defUnit)

end

function H047_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --粘稠鼻液
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A181')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 450, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "channel")
            return
        end
        GroupClear(unitG)
    end
    --刺针扫射
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A182')))
    then
        IssueImmediateOrder( attacker, "fanofknives" )
        return
    end
    --刺针扫射-皮肤
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A281')))
    then
        IssueImmediateOrder( attacker, "fanofknives" )
        return
    end
end