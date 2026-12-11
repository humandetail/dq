local i204_Unit = {}
local i204_Timer = {}
function i204_Action(attacker, defUnit)
    local index = IsInTable(attacker, i204_Unit)
    if(25 < GetRandomInt( 1, 100 ) or -1 ~= index) then
        return
    end
    index = AddArrAny(i204_Unit, attacker)
    
    local timer = CreateTimer()
    TimerStart(timer, 0.4, false, i204_time_end)
    i204_Timer[index] = timer
    local point = GetUnitLoc(attacker)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(attacker), point, 0, 'T050', 1, 2, 'q007' )
    SetUnitUserData(temp, GetUnitUserData(attacker))
    SetUnitState(temp, ConvertUnitState(0x12), GetUnitState(attacker, ConvertUnitState(0x12)) + GetUnitState(attacker, ConvertUnitState(0x13)))
    IssueTargetOrder( temp, "attack", defUnit )
end

function i204_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i204_Timer)
    DestroyTimer(timer)
    i204_Unit[index] = nil
    i204_Timer[index] = nil
end