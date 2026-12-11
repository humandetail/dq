local japi = require 'jass.japi'
function H077_Damage(realAtker,attacker, defUnit)
    --地精工程师埋地雷炸了改成魔法伤害
    if GetUnitTypeId(attacker) == GetId('q337') then
        A337_damage(attacker, defUnit)
    end
end

function H077_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --埋布炸弹
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A337')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "devourmagic", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --麻痹陷阱
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A338')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "stasistrap", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --遥控炸弹
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A339')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "web", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --引爆
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A340')))
    then
        local A340_Num = 0
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
        for _ in _loop_() do
            unit = FirstOfGroup(unitG)
            if (nil == unit) then 
                GroupClear(unitG)
                break 
            end
            GroupRemoveUnit(unitG, unit)
            if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then 
                A340_Num = A340_Num + 1
             end
        end
        local flag = false
        local index = GetUnitUserData(attacker)
        if nil ~= A339_Arr[index] and 1 <= GetArrRealLen(A339_Arr[index]) then
            flag = true
        end
        if 8 < A340_Num and flag then
            IssueImmediateOrder( attacker, "tankloadpilot" )
            return

        end
        GroupClear(unitG)
    end

end