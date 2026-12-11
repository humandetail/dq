
N551_Unit = {}
local N551_Timer = {}

local function time_Over( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N551_Timer)
    local unit = N551_Unit[index]
    DestroyTimer(timer)
    N551_Unit[index] = nil
    N551_Timer[index] = nil
end

function N551_Action( unit )
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T071', 1, 1 ) 
    IssueTargetOrder( temp, "innerfire", unit )
    local index = IsInTable(unit, N551_Unit)
    local timer
    if(-1 ~= index) then
        timer = N551_Timer[index]
        DestroyTimer(timer)
        timer = CreateTimer()
        TimerStart(timer, 18, false, time_Over)
        N551_Timer[index] = timer
        return
    end
    local index = AddArrAny(N551_Unit, unit)
    timer = CreateTimer()
    TimerStart(timer, 18, false, time_Over)
    N551_Timer[index] = timer
    local eff = CreateEffByUnit("QN_DUN_2.mdx", unit, "origin", 18, 1)
end