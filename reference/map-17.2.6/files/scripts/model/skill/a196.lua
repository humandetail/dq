local A196_timerARR = {}
local Rest_num_ARR = {}
local function A196_clean(index,unit)
    UnitRemoveAbility(unit, GetId('T227'))
    UnitRemoveAbility(unit, GetId("T399"))
    UnitRemoveAbility(unit, GetId('T217'))

    UnitRemoveAbility(unit, GetId('B170'))
    DestroyTimer(timer)
    A196_timerARR[index] = nil
    Rest_num_ARR[index] = nil
end

local function A196_buff_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A196_timerARR)
    local unit = Tower_ALL[index]
    A196_clean(index,unit)
end

function A196_Action(unit)
    local index = GetUnitUserData(unit)
    local Lv = GetUnitAbilityLevel(unit, GetId('A196'))
    local Rest_num = 0
    if(6 == Lv) then
        Rest_num = 6
    elseif(5 == Lv) then
        Rest_num = 5
    elseif(4 == Lv) then
        Rest_num = 5
    elseif(3 == Lv) then
        Rest_num = 4
    elseif(2 == Lv) then
        Rest_num = 4
    elseif(1 == Lv) then
        Rest_num = 3
    else
        return
    end
    Rest_num_ARR[index] = Rest_num
    if(GetUnitTypeId(unit) == GetId('G080')) then
        UnitAddAbility(unit, GetId("T227"))
    elseif(GetUnitTypeId(unit) == GetId('G111')) then
        UnitAddAbility(unit, GetId("T399"))
    else
        UnitAddAbility(unit, GetId("T217"))
    end
    local timer = A196_timerARR[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    A196_timerARR[index] = timer
    TimerStart(timer, 3, false, A196_buff_end)
end

function A196_add_num(unit)
    local index = GetUnitUserData(unit)
    local Rest_num = Rest_num_ARR[index]
    Rest_num = Rest_num - 1
    Rest_num_ARR[index] = Rest_num
    if(Rest_num == 0)then
        A196_clean(index,unit)
        return
    end
end