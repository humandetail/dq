local N564_Timer
local N564_Timer_Count
local N564_Points = {}
local N564_Unit
local N564_Max_Count
local N564_Cur_Count
local N564_index
local N564_time_count = 0
local japi = require "jass.japi"

local function N564_end()
    if(nil ~= N564_Timer) then
        DestroyTimer(N564_Timer)
    end
    if(nil ~= N564_Timer_Count) then
        DestroyTimer(N564_Timer_Count)
    end
    N564_Timer_Count = nil
    N564_Timer = nil
    N564_Unit = nil
    N564_Points = {}
    N564_index = 1
    N564_time_count = 0
end

local function N564_Action_Handler()
    if(nil == N564_Points[N564_index]) then
        return
    end
    local point = N564_Points[N564_index]
    CreateEffAtLoc("AZ_Kaer_T1.mdx", point, 1, 1)
    local temp = CreateTempAndSetAbilityLv(Player(11), point, 0, 'T111', 1, 1 )
    IssueImmediateOrder( temp, "stomp" )
    RemoveLocation(point)
    N564_index = N564_index + 1
end

local function N564_count()
    if(nil == N564_Unit) then
        N564_end()
        return
    end
    N564_time_count = N564_time_count + 0.1
    if(8 < N564_time_count) then
        return
    end
    N564_Cur_Count = N564_Cur_Count + 0.1
    if(N564_Cur_Count < N564_Max_Count) then
        return
    end
    N564_Cur_Count = 0
    N564_Max_Count = N564_Max_Count - 0.2
    if(N564_Max_Count < 0.1) then
        N564_Max_Count = 0.1
    end
    local temp_x = GetUnitX(N564_Unit) + GetRandomInt(1, 2400) - 1200
    local temp_y = GetUnitY(N564_Unit) + GetRandomInt(1, 2400) - 1200
    local point = Location(temp_x, temp_y)
    --AddArrAny(N564_Points, point)
    N564_Points[#N564_Points + 1] = point
    local skillLv = GetUnitAbilityLevel(N564_Unit, GetId('N564'))
    if(0 == skillLv) then
        return
    end
    local effSpd = 0.8 + (skillLv - 1) * 0.05
    local delayTime = 1.9 - skillLv * 0.06
    local eff = CreateEffAtLoc("AZ_Kaer_T2.MDX", point, 1, 1)
    japi.EXSetEffectSpeed( eff, effSpd )
    delayTimeRunFunc(N564_Action_Handler, delayTime)
end

function N564_Action(skillUnit)
    N564_Unit = skillUnit
    if(nil ~= N564_Timer) then
        DestroyTimer(N564_Timer)
    end
    N564_Timer = CreateTimer()
    TimerStart(N564_Timer, 10, false, N564_end)

    if(nil ~= N564_Timer_Count) then
        DestroyTimer(N564_Timer_Count)
    end
    N564_Timer_Count = CreateTimer()
    TimerStart(N564_Timer_Count, 0.1, true, N564_count)
    N564_time_count = 0
    N564_Cur_Count = 0
    N564_Max_Count = 1
    N564_index = 1
end