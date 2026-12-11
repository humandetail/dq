
local i238_Timer = {}
local i238_Unit = {}
local i238_Count = {}
function i238_Acition(unit)
    local count = 250
    local maxMANA = GetUnitState(unit, UNIT_STATE_MAX_MANA)
    local curMANA = GetUnitState(unit, UNIT_STATE_MANA)
    if(250 > maxMANA - curMANA) then
        count = maxMANA - curMANA
    end
    SetUnitState(unit,UNIT_STATE_MANA , GetUnitState( unit,UNIT_STATE_MANA ) + count)
    
    local timer = CreateTimer()
    TimerStart(timer, 7, false, i238_time_end)
    local index = AddArrAny(i238_Timer, timer)
    i238_Unit[index] = unit
    i238_Count[index] = count
    --刀圈春季战令 灵魂契约
    Mall_ActivityTask_Update_Spring(GetOwningPlayer(unit),2,1)
end

function i238_time_end() 
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i238_Timer)
    DestroyTimer(timer)
    local unit = i238_Unit[index]
    local count = i238_Count[index]
    if(nil ~= unit) then
        local curMANA = GetUnitState(unit, UNIT_STATE_MANA)
        if(count > curMANA) then
            count = curMANA
        end
        SetUnitState(unit,UNIT_STATE_MANA , curMANA - count)
    end
    --DisplayTextToForce(GetPlayersAll(), "进入了魂戒")
    i238_Unit[index] = nil
    i238_Timer[index] = nil
    i238_Count[index] = nil
end
