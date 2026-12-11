local A383_NumArr = {}
local A383_Timer = {}
local A383_Atk = {}
local A383_Units = {}

local function A383_GetNum(level)
    local num = 0
    if 1 == level then
        num = 3
    elseif 2 == level then
        num = 4
    elseif 3 == level then
        num = 5
    elseif 4 == level then
        num = 6
    elseif 5 == level then
        num = 7
    elseif 6 == level then
        num = 8
    end
     return num
end

local function A383_Clear_Atk(unit)
    local index
    local timer
    if nil == unit then
        timer = GetExpiredTimer()
        index = IsInTable(timer, A383_Timer)
    else
        index = IsInTable(unit, A383_Units)
        timer = A383_Timer[index]
    end
    local atk = A383_Atk[index]
    unit = A383_Units[index]
    SetUnitState(unit, ConvertUnitState(0x13), GetUnitState(unit, ConvertUnitState(0x13)) - atk)
    DestroyTimer(timer)
    A383_Units[index] = nil
    A383_Atk[index] = nil
    A383_Timer[index] = nil
end

function A383_Action(unit)
    --local index = GetUnitUserData(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A383'))
    if  1 > level or nil == unit then return end 

    if -1 ~= IsInTable(unit, A383_Units) then
        A383_Clear_Atk(unit)
    end

    local timer = CreateTimer()
    local num = A383_GetNum(level)
    local atk = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
    atk = math.floor(atk * 0.25 * level)
    SetUnitState(unit, ConvertUnitState(0x13), GetUnitState(unit, ConvertUnitState(0x13)) + atk)
    TimerStart(timer, num, false, A383_Clear_Atk)
    local index = AddArrAny(A383_Timer, timer)
    A383_Timer[index] = timer
    A383_Atk[index] = atk
    A383_Units[index] = unit
    CreateEffByUnit("T2395.MDX",unit, "hand left", 4, 1)
end