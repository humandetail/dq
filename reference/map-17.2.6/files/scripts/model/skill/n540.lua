N540_Unit = {}
local N540_Timer = {}
local N540_bool= {}
local N540_Speed= {}
local N540_SpeedCount= {}
local N540_FlagX = {}
local N540_FlagY = {}

local function time_rate()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N540_Timer)
    local unit = N540_Unit[index]
    local wight = GetUnitFlyHeight(unit)
    
    if(750 + GetUnitDefaultFlyHeight(unit) < wight) then
        N540_bool[index] = 0
    end
    if(2 > N540_Speed[index]) then
        N540_Speed[index] = 2
    elseif(150 < N540_Speed[index]) then
        N540_Speed[index] = 150
    end
    if(1 == N540_bool[index]) then
        wight = wight + N540_Speed[index]
        N540_Speed[index] = N540_Speed[index] - 0.7
    else
        wight = wight - N540_Speed[index]
        N540_Speed[index] = N540_Speed[index] + 0.8
    end
    SetUnitFlyHeight( unit, wight, 0 )
    local countX = 20
    local countY = 20
    if(1 < N540_SpeedCount[index]) then
        countY = countY / N540_SpeedCount[index]
    else
        countX = countX * N540_SpeedCount[index]
    end
    countX = GetUnitX(unit) + countX * N540_FlagX[index]
    countY = GetUnitY(unit) + countY * N540_FlagY[index]
    if(-5000 > countX) then
        countX = -5000
    elseif(5000 < countX) then
        countX = 5000
    end
    if(-4700 > countY) then
        countY = -4700
    elseif(4700 < countY) then
        countY = 4700
    end
    SetUnitX( unit, countX)
    SetUnitY( unit, countY)

    if(wight <= GetUnitDefaultFlyHeight(unit) or nil == unit ) then
        if(nil ~= unit) then
            SetUnitFlyHeight( unit, GetUnitDefaultFlyHeight(unit), 0.00 )
            CreateEffAtLoc("Abilities\\Spells\\Orc\\WarStomp\\WarStompCaster.mdl", GetUnitLoc(unit), 1, 1)
            PauseUnit( unit, false )
        end
        DestroyTimer(timer)
        N540_Unit[index] = nil
        N540_Timer[index] = nil
        N540_bool[index] = nil
        N540_Speed[index] = nil
        N540_SpeedCount[index]= nil
        N540_FlagX[index] = nil
        N540_FlagY[index] = nil
        return
    end
end

function N540_Action( defUnit )
    local index = IsInTable(defUnit, N540_Unit)
    local unit = GetTriggerUnit()
    if(-1 ~= index) then
        return
    end
    UnitAddAbility( defUnit, GetId('Arav') )
    UnitRemoveAbility( defUnit, GetId('Arav') )
    PauseUnit( defUnit, true )
    local timer = CreateTimer()
    TimerStart(timer, 0.01, true, time_rate)
    index = AddArrAny(N540_Unit, defUnit)
    N540_Timer[index] = timer
    N540_bool[index] = 1
    N540_Speed[index] = 30
    N540_SpeedCount[index] = math.abs((GetUnitX(defUnit) - GetUnitX(unit)) / (GetUnitY(defUnit) - GetUnitY(unit)))
    N540_FlagX[index] = 1
    if(0 > GetUnitX(defUnit) - GetUnitX(unit)) then
        N540_FlagX[index] = -1
    end
    N540_FlagY[index] = 1
    if(0 > GetUnitY(defUnit) - GetUnitY(unit)) then
        N540_FlagY[index] = -1
    end
end


function N540_Damage(skillUnit)
    local skillUnit = GetTriggerUnit()
    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)
    local unitG = CreateGroup()
    local point = GetUnitLoc(skillUnit)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 2000, null)

    local unit
    local arr = {}
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(false == IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and IsUnitType(unit, UNIT_TYPE_HERO) and 0 >= GetUnitAbilityLevel(unit, GetId('T069'))) then
            arr[#arr + 1] = unit
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    if(0 < #arr) then
        IssueTargetOrder( skillUnit, "harvest", arr[GetRandomInt( 1, #arr)] )
    end
end