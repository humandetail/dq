local i149_Unit = {}
i149_Units = {}
i149_Timer = {}
i149_Timer_Count = {}
function i149_Action(attacker, defUnit)
    local index = IsInTable(attacker, i149_Unit)
    if(-1 == index) then
        index = AddArrAny(i149_Unit, attacker)
    end
    local temp = i149_Units[index]
    local timer = i149_Timer[index]
    if(nil == temp) then
        if(nil ~= timer) then
            DestroyTimer(timer)
        end
        timer = CreateTimer()
        TimerStart(timer, 10, false, i149_Time_Over)
        i149_Timer[index] = timer
        temp = CreateUnitAtLoc(GetOwningPlayer(attacker), GetId('q004'), GetUnitLoc(attacker), 0)
        i149_Units[index] = temp
    end
    IssueTargetOrder( temp, "attack", defUnit )
    local Ctimer = i149_Timer_Count[index]
    if(nil ~= Ctimer) then
        PauseTimer(Ctimer)
    else
        Ctimer = CreateTimer()
        i149_Timer_Count[index] = Ctimer
    end 
    TimerStart(Ctimer, 1, false, i149_Stop_Atk)
end

function i149_Time_Over( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i149_Timer)
    local unit = i149_Units[index]
    if(nil ~= unit) then
        RemoveUnit(unit)
    end
    DestroyTimer(timer)
    DestroyTimer(i149_Timer_Count[index])
    i149_Unit[index] = nil
    i149_Units[index] = nil
    i149_Timer[index] = nil
    i149_Timer_Count[index] = nil
end

function i149_Stop_Atk()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i149_Timer_Count)
    local unit = i149_Units[index]
    IssueImmediateOrder( unit, "stop" )
end