local japi = require "jass.japi"
function i115_Action( )
    local attacker = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    

    local flag = 0.45
    local range = 380
    if(nil ~= HasItem(attacker, GetId('i209'))) then
        flag = 0.9
        range = 520
    elseif (nil ~= HasItem(attacker, GetId('i452'))) then
        flag = 1.1
        range = 600
    elseif (nil ~= HasItem(attacker, GetId('i457'))) then
        flag = 1.2
        range = 600 
    end
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, range, null)
    local unit
    local effLoc
    local moneyFlag
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and unit ~= defUnit and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            effLoc = GetUnitLoc(unit)
            moneyFlag = 1
            if(GetUnitTypeId(unit) == GetId('m999') or GetUnitTypeId(unit) == GetId('m998')) then
                moneyFlag = 0.2
            end
            SetRealDamage(attacker, unit, japi.GetEventDamage(0) * flag * moneyFlag)
            if(true == TxShow) then
                CreateEffAtLoc("Abilities\\Spells\\Other\\Cleave\\CleaveDamageTarget.mdl", effLoc, 0.5)
            end
            RemoveLocation(effLoc)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end