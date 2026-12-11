local N136_timers = {}
local N136_defUnit = {}

local function N136_timer_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N136_timers)
    DestroyTimer(timer)
    N136_timers[index] = nil
    N136_defUnit[index] = nil
end

function N136_Action(unit)
    local defUnit = GetTriggerUnit()
    --判断受击单位是都有生命
    if(0 >= GetUnitState(defUnit, UNIT_STATE_LIFE))then
        return 
    end
    local index = IsInTable(defUnit, N136_defUnit)
    --内置CD
    if(-1 ~= index) then
        return
    end

    local time = 1.5
    local randomFlag = 0
    local skillId = 'T141'
    --判断缠绕的等级
    if(1 == GetUnitAbilityLevel(unit, GetId('N136')))then
        randomFlag = 10
        skillId = 'T141'
        time = 1.5
    else
        randomFlag = 20
        skillId = 'T142'
        time = 2.5
    end
    --判断几率
    if(randomFlag < GetRandomInt( 1, 100 )) then
        return
    end
    --内置CD
    local timer = CreateTimer()
    index = AddArrAny(N136_defUnit, defUnit)
    TimerStart(timer, time, false, N136_timer_end)
    N136_timers[index] = timer
    local point = GetUnitLoc(defUnit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0,skillId, 1, 1 )
    IssueTargetOrder( temp, "ensnare", defUnit )
end