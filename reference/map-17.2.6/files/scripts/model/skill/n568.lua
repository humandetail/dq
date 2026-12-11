local japi = require "jass.japi"
N568_Unit = {}
N568_Timer = {}
N568_Eff = {}
N568_Count = {}
local Sumtime = 25
local function N568_Over(index )
    local unit = N568_Unit[index]
    local timer = N568_Timer[index]
    local eff = N568_Eff[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    if(nil ~= eff) then
        DestroyEffect(eff)
        if(nil ~= unit) then
            --CreateEffByUnit("Frost_Nova_1.mdx", unit, "overhead", 0.5, 0.2)
        end
    end
    N568_Unit[index] = nil
    N568_Timer[index] = nil
    N568_Eff[index] = nil
    N568_Count[index] = 0
end

local function N568_TimerOver()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N568_Timer)
    N568_Over(index)
end

function N568_Action1( unit )
    local index = AddArrAny(N568_Unit, unit)
    local skill = GetUnitAbilityLevel(unit, GetId('N568'))
    local timer = CreateTimer()
    local Count = 50 + skill * 2
    N568_Timer[index] = timer
    N568_Eff[index] = CreateEffByUnit("T1570.mdx", unit, "origin", Sumtime)
    N568_Count[index] = Count
    TimerStart(timer, Sumtime, false, N568_TimerOver)
end

function N568_Action2(defUnit)
    local index = IsInTable(defUnit, N568_Unit)
    --DisplayTextToForce(GetPlayersAll(), index)
    if(-1 == index) then
        IssueImmediateOrder( defUnit, "berserk" )
        return
    end
    N568_Count[index] = N568_Count[index] - 1
    if(0 > N568_Count[index]) then
        N568_Over(index)
        return
    end
    japi.EXSetEventDamage(0)
end