local i153_Unit = {}
i153_Units = {}
i153_Timer = {}
i153_Timer_Count = {}
function i153_Action(attacker, defUnit)
    local index = IsInTable(attacker, i153_Unit)
    if(-1 == index) then
        index = AddArrAny(i153_Unit, attacker)
    end
    local temp = i153_Units[index]
    local timer = i153_Timer[index]
    if(nil == temp) then
        if(nil ~= timer) then
            DestroyTimer(timer)
        end
        timer = CreateTimer()
        TimerStart(timer, 10, false, i153_Time_Over)
        i153_Timer[index] = timer
        temp = CreateUnitAtLoc(GetOwningPlayer(attacker), GetId('q005'), GetUnitLoc(attacker), 0)
        i153_Units[index] = temp
    end
    IssueTargetOrder( temp, "attack", defUnit )
    local Ctimer = i153_Timer_Count[index]
    if(nil ~= Ctimer) then
        PauseTimer(Ctimer)
    else
        Ctimer = CreateTimer()
        i153_Timer_Count[index] = Ctimer
    end
    TimerStart(Ctimer, 1, false, i153_Stop_Atk)
end

function i153_Time_Over( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i153_Timer)
    local unit = i153_Units[index]
    if(nil ~= unit) then
        RemoveUnit(unit)
    end
    DestroyTimer(timer)
    DestroyTimer(i153_Timer_Count[index])
    i153_Unit[index] = nil
    i153_Units[index] = nil
    i153_Timer[index] = nil
    i153_Timer_Count[index] = nil
end

function i153_Stop_Atk()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i153_Timer_Count)
    local unit = i153_Units[index]
    IssueImmediateOrder( unit, "stop" )
end