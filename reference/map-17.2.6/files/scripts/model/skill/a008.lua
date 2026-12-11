local japi = require 'jass.japi'
function A008_Action( skillTarLoc )
    local unit = GetTriggerUnit()
    local point = GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T003', GetUnitAbilityLevel(unit, GetId('A008')), 1.5, 'q006' )
    RemoveLocation(point)
    SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
    point = skillTarLoc
    IssuePointOrderLoc( temp, "breathoffire", point)
    --RemoveLocation(point)

    local angle = AngleBetweenPoints(GetUnitLoc(unit), skillTarLoc)
    local eff
    if(true == TxShow and GetUnitAbilityLevel(unit, GetId('A239')) > 0 ) then
        eff = CreateEffAtLoc("bingpenhuo.mdx", GetUnitLoc(unit), 2, 1.2)
        japi.EXEffectMatRotateZ( eff, angle)
    else
        eff = CreateEffAtLoc("AZ_HYHX.mdx", GetUnitLoc(unit), 2, 1.2)
        japi.EXEffectMatRotateZ( eff, angle)
    end
    --CreateEffByUnit("AZ_HYHX.mdx", unit, "origin", 2, 1)
    RemoveLocation(skillTarLoc)  
    RemoveLocation(point) 
end

local A008_Unit = {}
local A008_Loc = {}
local A008_Timer_Rate = {}
local A008_Time_end = {}


local function time_end( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A008_Time_end)
    DestroyTimer(timer)
    timer = A008_Timer_Rate[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end

    RemoveLocation(A008_Loc[index]) 

    A008_Unit[index] = nil
    A008_Loc[index] = nil
    A008_Timer_Rate[index] = nil
    A008_Time_end[index] = nil
end

local function time_rate( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A008_Timer_Rate)
    local hero = A008_Unit[index]
    if(nil == hero) then
        return
    end
    local point = A008_Loc[index]

    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, GetLocationX(point), GetLocationY(point), 150, null)

    local damage = GetUnitState(hero, UNIT_STATE_LIFE) * 0.3
    if(0 < GetUnitAbilityLevel(hero, GetId('B031'))) then
        damage = GetUnitState(hero, UNIT_STATE_LIFE) * 0.4
    end
    local unit
    local arr = {}
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            SetPhyDamage( hero, unit, damage )
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

function A008_Damage(realAtker, defUnit)
    local unitPlayerCount = 0
    local unitCount = 0
    local maxCount = 1 + GetUnitAbilityLevel(realAtker, GetId('A008'))
    for i,v in pairs(A008_Unit) do
        if(nil ~= v) then
            if(realAtker == v) then
                unitCount = unitCount + 1
            end
            if(GetOwningPlayer(v) == GetOwningPlayer(realAtker)) then
                unitPlayerCount = unitPlayerCount + 1
            end
        end
    end
    if(maxCount <= unitCount) then
        return
    end
    if(11 < unitPlayerCount) then
        return
    end

    local point = GetUnitLoc(defUnit)
    local time = 4 + 0.5 * GetUnitAbilityLevel(realAtker, GetId('A009'))
    if(true == TxShow) then
        CreateEffAtLoc("Environment\\LargeBuildingFire\\LargeBuildingFire1.mdl", point, time, 1)
    end
    local timer = CreateTimer()
    TimerStart(timer, time, false, time_end)
    local index = AddArrAny(A008_Time_end, timer)

    A008_Loc[index] = point
    A008_Unit[index] = realAtker
    timer = CreateTimer()
    TimerStart(timer, 0.9, true, time_rate)
    A008_Timer_Rate[index] = timer
end