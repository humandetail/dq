local N538_Unit = {}
local N538_Timers = {}
local N538_Timer_rate = {}

local function SleepToDef( skillUnit )
    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)
    local unitG = CreateGroup()
    local point = GetUnitLoc(skillUnit)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 2500, null)

    local unit
    local temp
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(false == IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(skillUnit), point, 0, 'T070', 1, 1)
            IssueTargetOrder( temp, "sleep", unit )
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

local function time_rate(  )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N538_Timer_rate)
    local skillUnit = N538_Unit[index]
    if(nil == skillUnit or 0 >= GetUnitState(skillUnit, UNIT_STATE_LIFE) ) then
        DestroyTimer(timer)
        return
    end
    SleepToDef(skillUnit)
end

local function timer_over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N538_Timers)
    DestroyTimer(timer)
    timer = N538_Timer_rate[index]
    DestroyTimer(timer)
    N538_Unit[index] = nil
    N538_Timers[index] = nil
    N538_Timer_rate[index] = nil
end

function N538_Action()
    local skillUnit = GetTriggerUnit()
    local timer
    local timer_rate
    local index = IsInTable(skillUnit, N538_Unit)
    if(-1 == index) then
        Play_Sound("song_of_the_siren.wav", 12)
        CreateEffByUnit("AZ_xiaonajia01_G.MDX", skillUnit, "origin", 15, 1)
        index = AddArrAny(N538_Unit, skillUnit)
        timer = CreateTimer()
        N538_Timers[index] = timer
        TimerStart(timer, 15, false, timer_over)
        timer_rate = CreateTimer()
        N538_Timer_rate[index] = timer_rate
        TimerStart(timer_rate, 1.2, true, time_rate)
        SleepToDef(skillUnit)
    end
end