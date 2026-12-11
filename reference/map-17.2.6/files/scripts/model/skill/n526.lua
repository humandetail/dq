local japi = require "jass.japi"
N526_Unit = {}
N526_Timer = {}
N526_Eff = {}
N526_Count = {}
local Sumtime = 20
local Count = 50
local function N526_Over(index )
    local unit = N526_Unit[index]
    local timer = N526_Timer[index]
    local eff = N526_Eff[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    if(nil ~= eff) then
        DestroyEffect(eff)
        if(nil ~= unit) then
            --CreateEffByUnit("Frost_Nova_1.mdx", unit, "overhead", 0.5, 0.2)
        end
    end
    N526_Unit[index] = nil
    N526_Timer[index] = nil
    N526_Eff[index] = nil
    N526_Count[index] = 0
end

local function N526_TimerOver()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N526_Timer)
    N526_Over(index)
end

function N526_Action1(  )
    local unit = GetTriggerUnit()
    local index = AddArrAny(N526_Unit, unit)
    local timer = CreateTimer()
    N526_Timer[index] = timer
    N526_Eff[index] = CreateEffByUnit("WaterBubble.mdx", unit, "origin", Sumtime)
    N526_Count[index] = Count
    TimerStart(timer, Sumtime, false, N526_TimerOver)
end

function N526_Action2(  )
    local defUnit = GetTriggerUnit()
    local index = IsInTable(defUnit, N526_Unit)
    if(-1 == index) then
        IssueImmediateOrder( defUnit, "berserk" )
        return
    end
    N526_Count[index] = N526_Count[index] - 1
    if(0 > N526_Count[index]) then
        N526_Over(index)
        return
    end
    japi.EXSetEventDamage(0)
end