local A191_nowNumber = {}
local A191_Timers = {}
local A191_TarLoc = {}
local A191_TimerUp = {}
local A191_UnitArr = {}
local japi = require "jass.japi"

local function a191_Recovery()
    local time = GetExpiredTimer()
    local index = IsInTable(time, A191_TimerUp)
    local unitArray = {}
    unitArray = A191_UnitArr[index]
    for i, v in pairs(unitArray) do
        if (0 < GetUnitState(v, UNIT_STATE_LIFE) and GetUnitAbilityLevel(v, GetId('T212')) <= 0) then
            PauseUnit( v, false )
        end
    end
    DestroyTimer(time)
    A191_TimerUp[index] = nil
    A191_UnitArr[index] = nil
end

local function a191_PauseUnit(unit,position)
    local index = GetUnitUserData(unit)
    local loc_x = GetLocationX(position)
    local loc_y = GetLocationY(position)
    local unitG = CreateGroup()
    local unitArray = {}
    local defUnit
    local angle 
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defUnit, Player(11)) ) then
            angle = AngleBetweenPoints(GetUnitLoc(defUnit), position)
            SetUnitFacing(defUnit, math.floor(angle))
            PauseUnit( defUnit, true )
            AddArrAny(unitArray,defUnit)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)  
    if(0 < #unitArray) then
        local time = CreateTimer()
        local time_num = 0.6
        if Has_A_Item(unit) then
            time_num = 0.9
        end
        TimerStart(time, time_num, false, a191_Recovery)
        A191_TimerUp[index] = time
        A191_UnitArr[index] = unitArray
    end
end

local function a191_Skill_Loop_End(time)
    local index = IsInTable(time, A191_Timers)
    DestroyTimer(time)
    A191_Timers[index] = nil
    A191_TarLoc[index] = nil
    A191_nowNumber[index] = nil
end

local function a191_Skill_Loop()
    local time = GetExpiredTimer()
    local index = IsInTable(time, A191_Timers)
    local unit = Tower_ALL[index]
    local position = A191_TarLoc[index]
    a191_PauseUnit(unit,position)
    local Number = A191_nowNumber[index]
    A191_nowNumber[index] = Number + 1
    if (3 <= A191_nowNumber[index]) then 
        a191_Skill_Loop_End(time)
    end
end

function A191_Action( unit,skillTarLoc)
    local Number = 0
    local index = GetUnitUserData(unit)
    local time = A191_Timers[index]
    if(nil ~= time) then
        a191_Skill_Loop_End(time)
    end
    time = CreateTimer()
    local eff
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G116')) then
        eff = CreateEffAtLoc("Hero_KeeperOfTheLight_N1S_E_Target.mdx", skillTarLoc, 6,2)
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('H049')) then
        eff = CreateEffAtLoc("hero_grandmagus_n1s_q_missile.mdx", skillTarLoc, 6,1)
        japi.EXSetEffectZ(eff,250)
    end
    a191_PauseUnit(unit,skillTarLoc)
    TimerStart(time, 1.5, true, a191_Skill_Loop)
    A191_Timers[index] = time
    A191_TarLoc[index] = skillTarLoc
    A191_nowNumber[index] = Number
end