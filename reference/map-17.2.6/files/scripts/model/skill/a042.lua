
local A042_Timer = {}
local A042_Count = {}
local A042_Unit = {}
function A042_Action(defUnit )
    local skillUnit = GetTriggerUnit()
    local index = IsInTable(skillUnit, Tower_ALL)
    local level = GetUnitAbilityLevel(skillUnit, GetId('A042'))
    local flag = 0
    if(1 == level) then
        flag = 0.10
    elseif (2 == level) then
        flag = 0.11
    elseif (3 == level) then
        flag = 0.12
    elseif (4 == level) then
        flag = 0.13
    elseif (5 == level) then
        flag = 0.14
    elseif (6 == level) then
        flag = 0.15
    end
    if(0 == flag) then
        return
    end
    local addAtk = flag * GetUnitState(defUnit, UNIT_STATE_MAX_LIFE)
    if(8000 < addAtk) then
        addAtk = 8000
    end
    --KillUnit(defUnit)
    --SetRealDamage( skillUnit, defUnit, 9999999 )
    UnitKillUnit(skillUnit, defUnit)
    SetUnitState(skillUnit, ConvertUnitState(0x13), GetUnitState(skillUnit, ConvertUnitState(0x13)) + addAtk)
    local timer = CreateTimer()
    TimerStart(timer, 120, false, A042_time_end)
    
    local key = AddArrAny(A042_Timer, timer)
    A042_Count[key] = addAtk
    A042_Unit[key] = index
end

function A042_time_end( )
    local timer = GetExpiredTimer()
    local key = IsInTable(timer, A042_Timer)
    local skillUnit = Tower_ALL[A042_Unit[key]]
    if(nil ~= skillUnit) then
        SetUnitState(skillUnit, ConvertUnitState(0x13), GetUnitState(skillUnit, ConvertUnitState(0x13)) - A042_Count[key])
    end
    DestroyTimer(timer)
    A042_Unit[key] = nil
    A042_Timer[key] = nil
    A042_Count[key] = 0
end