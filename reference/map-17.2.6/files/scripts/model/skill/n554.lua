function N554_Damage(defUnit)
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    local point = GetUnitLoc(defUnit)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 2000, null)

    local unit
    local arr = {}
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(false == IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and IsUnitType(unit, UNIT_TYPE_HERO)) then
            arr[#arr + 1] = unit
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    if(0 < #arr) then
        IssueTargetOrder( defUnit, "cannibalize", arr[GetRandomInt( 1, #arr)] )
    end
end

local N554_timer = {}
local N554_loc = {}
local function time_Over_Handle()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N554_timer)
    DestroyTimer(timer)
    local temp = CreateTempAndSetAbilityLv(Player(11), N554_loc[index], 0, 'T073', 1, 1 ) 
    IssueImmediateOrder( temp, "stomp" )

    N554_timer[index] = nil
    N554_loc[index] = nil
end
local function time_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N554_timer)
    DestroyTimer(timer)
    CreateEffAtLoc("Units\\NightElf\\Wisp\\WispExplode.mdl", N554_loc[index], 1, 4)
    timer = CreateTimer()
    TimerStart(timer, 0.5, false, time_Over_Handle)
    N554_timer[index] = timer
end

function N554_Action(unit, defUnit)
    local timer = CreateTimer()
    TimerStart(timer, 1.5, false, time_Over)
    local index = AddArrAny(N554_timer, timer)
    N554_loc[index] = GetUnitLoc(defUnit)
    CreateEffAtLoc("eff_target.mdx", N554_loc[index], 1.5, 2.2)
end