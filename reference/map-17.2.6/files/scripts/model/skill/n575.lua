local japi = require "jass.japi"
N575_Unit = {}
N575_Timer = {}
N575_Eff = {}
N575_Count = {}
local Sumtime = 15
local Count = 120000
local function N575_Over(index )
    local unit = N575_Unit[index]
    local timer = N575_Timer[index]
    local eff = N575_Eff[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    if(nil ~= eff) then
        DestroyEffect(eff)
        if(nil ~= unit) then
            --CreateEffByUnit("Frost_Nova_1.mdx", unit, "overhead", 0.5, 0.2)
        end
    end
    N575_Unit[index] = nil
    N575_Timer[index] = nil
    N575_Eff[index] = nil
    N575_Count[index] = 0
end

local function N575_TimerOver()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N575_Timer)
    N575_Over(index)
end

function N575_Action1(  )
    local unit = GetTriggerUnit()
    local index = AddArrAny(N575_Unit, unit)
    local timer = CreateTimer()
    N575_Timer[index] = timer
    N575_Eff[index] = CreateEffByUnit("Abilities\\Spells\\Other\\ImmolationRed\\ImmolationRedTarget.mdl", unit, "chest", Sumtime)
    N575_Count[index] = Count
    TimerStart(timer, Sumtime, false, N575_TimerOver)
end

function N575_Action2(  )
    local defUnit = GetTriggerUnit()
    local index = IsInTable(defUnit, N575_Unit)
    if(-1 == index) then
        IssueImmediateOrder( defUnit, "berserk" )
        return
    end
    if (japi.GetEventDamage(0) >= N575_Count[index]) then
        japi.EXSetEventDamage(japi.GetEventDamage(0) - N575_Count[index])
        N575_Count[index]  = 0
    else
        N575_Count[index] = N575_Count[index] - japi.GetEventDamage(0)
        japi.EXSetEventDamage(0)
    end
    
    if(0 >= N575_Count[index]) then
        N575_Over(index)
        return
    end
end