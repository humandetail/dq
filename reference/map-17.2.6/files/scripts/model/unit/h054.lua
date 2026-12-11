local japi = require "jass.japi"
function H054_Damage(realAtker,attacker, defUnit)
    if nil == realAtker then
        return
    end

    --风暴之眼
    if(GetUnitTypeId(attacker) == GetId('q051') or GetUnitTypeId(attacker) == GetId('q093'))
    then

        A206_Skilldamage(realAtker,attacker,defUnit)
    end

    --静电连接
    if(GetUnitTypeId(attacker) == GetId('q050'))
    then
        -- DisplayTextToForce(GetPlayersAll(), "Action")
        A205_Action(realAtker)
    end
end

function H054_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --等离子场
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A204')))
    then
        IssueImmediateOrder( attacker, "fanofknives" )
        return
    end
    --静电连接
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A205')))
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
    --风暴之眼
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A206')))
    then
        IssueImmediateOrder( attacker, "roar")
        return
    end
end