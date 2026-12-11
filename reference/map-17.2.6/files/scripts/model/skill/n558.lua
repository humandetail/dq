function N558_Damage( defUnit )
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    local point = GetUnitLoc(defUnit)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 999999, null)

    local unit
    local arr = {}
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(GetUnitTypeId(unit) == GetId('b115')) then
            arr[#arr + 1] = unit
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    if(0 < #arr) then
        IssueTargetOrder( defUnit, "harvest", arr[GetRandomInt( 1, #arr)] )
    end
end

local N558_Light = {}
local N558_time_rate = {}
local N558_time_over = {}
local N558_unit = {}
local N558_tar = {}

local function endLight( index )
    local lighting = N558_Light[index]
    local timer_rate = N558_time_rate[index]
    local timer_over = N558_time_over[index]
    DestroyTimer(timer_rate)
    DestroyTimer(timer_over)
    DestroyLightning(lighting)
    N558_Light[index] = nil
    N558_time_rate[index] = nil
    N558_time_over[index] = nil
    N558_unit[index] = nil
    N558_tar[index] = nil
end

local function time_over(  )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N558_time_over)
    endLight(index)
end

local function time_rate()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N558_time_rate)
    local lighting = N558_Light[index]
    local unit = N558_unit[index]
    local defUnit = N558_tar[index]
    if(nil == unit or nil == defUnit or 0 >= GetUnitState(unit, UNIT_STATE_LIFE) or 0 >= GetUnitState(defUnit, UNIT_STATE_LIFE)) then
        endLight(index)
        return
    end
    MoveLightningEx(lighting, true, GetUnitX(unit), GetUnitY(unit), 450, GetUnitX(defUnit), GetUnitY(defUnit), 100)
    local life = GetUnitState(unit, UNIT_STATE_LIFE) + GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.002
    if (GetUnitState(unit, UNIT_STATE_MAX_LIFE) < life) then
        life = GetUnitState(unit, UNIT_STATE_MAX_LIFE)
    end
    SetUnitState(unit, UNIT_STATE_LIFE, life)
end

function N558_Action( unit, defUnit )
    local lighting = AddLightningEx("DRAL", true, GetUnitX(unit), GetUnitY(unit), 450, GetUnitX(defUnit), GetUnitY(defUnit), 100)
    local index = AddArrAny(N558_Light, lighting)
    local timer = CreateTimer()
    TimerStart(timer, 0.1, true, time_rate)
    N558_time_rate[index] = timer
    timer = CreateTimer()
    TimerStart(timer, 8, true, time_over)
    N558_time_over[index] = timer
    N558_unit[index] = unit
    N558_tar[index] = defUnit
end