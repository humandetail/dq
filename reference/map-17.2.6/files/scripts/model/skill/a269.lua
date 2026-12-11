A269_Timers = {}
local A269_Number = {}

local function A269_End(timer)
    local index = IsInTable(timer, A269_Timers)
    DestroyTimer(timer)
    A269_Timers[index] = nil
    A269_Number[index] = nil
end

local function A269_Damage(unit)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local skillLv
    if(GetUnitTypeId(unit) == GetId('G094')) then
        skillLv = GetUnitAbilityLevel(unit, GetId('A276'))
    else
        skillLv = GetUnitAbilityLevel(unit, GetId('A269'))
    end
    SetPhyDamagePoint(unit, 0, 500, loc_x, loc_y, skillLv * 400 + 200)
end

local function A269_time_Loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A269_Timers)
    local unit = Tower_ALL[index]
    A269_Damage(unit)
    A269_Number[index] = A269_Number[index] + 1
    if A269_Number[index] >= 10 then
        A269_End(timer)
    end
end

function A269_Action(unit)
    local index = GetUnitUserData(unit)
    local timer = A269_Timers[index]
    if(nil ~= timer) then
        A269_End(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 1, true, A269_time_Loop)
    A269_Timers[index] = timer
    A269_Number[index] = 1
end