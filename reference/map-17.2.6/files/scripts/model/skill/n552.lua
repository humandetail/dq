
N552_Unit = {}
local N552_Timer = {}

local function time_Over( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N552_Timer)
    local unit = N552_Unit[index]
    DestroyTimer(timer)
    N552_Unit[index] = nil
    N552_Timer[index] = nil
end

function N552_Action( unit )
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T072', 1, 1 ) 
    IssueTargetOrder( temp, "innerfire", unit )
    local index = IsInTable(unit, N552_Unit)
    local timer
    if(-1 ~= index) then
        timer = N552_Timer[index]
        DestroyTimer(timer)
        timer = CreateTimer()
        TimerStart(timer, 18, false, time_Over)
        N552_Timer[index] = timer
        return
    end
    local index = AddArrAny(N552_Unit, unit)
    timer = CreateTimer()
    TimerStart(timer, 18, false, time_Over)
    N552_Timer[index] = timer

    local eff = CreateEffByUnit("QN_DUN_1.mdx", unit, "origin", 18, 1)
end