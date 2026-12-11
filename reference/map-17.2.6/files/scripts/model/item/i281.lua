
local i281_Unit = {}
local i281_Timer = {}

local function time_end()
    local timer = GetExpiredTimer()
    DestroyTimer(timer)
    local index = IsInTable(timer, i281_Timer)
    i281_Unit[index] = nil
    i281_Timer[index] = nil
end

function i281_Action(unit, defUnit)
    local index = IsInTable(defUnit, i281_Unit)
    if -1 ~= index then
        return
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T253', 1, 1 )
    IssueTargetOrder( temp, "thunderbolt", defUnit )
    index = AddArrAny(i281_Unit, defUnit)
    local timer = i281_Timer[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 8, false, time_end)
    i281_Timer[index] = timer
        --夏季战令 幽冥鬼火
        Mall_ActivityTask_Update_Sum(GetOwningPlayer(unit),7,1)
end