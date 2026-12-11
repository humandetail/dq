local A205_Timer = {}
local A205_Count = {}
local japi = require 'jass.japi'

local function Skill_End( index )
    local unit = Tower_ALL[index]
    local timer = A205_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    local count = A205_Count[index]
    if(nil ~= count and nil ~= unit) then
        local HeroAtk = GetUnitState(unit, ConvertUnitState(0x12))
        SetUnitState(unit, ConvertUnitState(0x12), HeroAtk - count)
    end
    A205_Timer[index] = nil
    A205_Count[index] = nil
end

local function Skill_Over(  )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A205_Timer)
    Skill_End(index)
end

function A205_Skill(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A205'))
    local point = GetUnitLoc(unit)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 400, null)     
    local tempSkill = "T229"
    if(GetUnitTypeId(unit) == GetId('G104')) then
        tempSkill = "T488"
    end
    local defUnit
    local temp
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempSkill, level, 6, 'q050' )
            SetUnitUserData(temp, index)
            IssueTargetOrder( temp, "drain", defUnit )
        end
    end

    if(nil ~= temp) then
        Skill_End(index)
        local timer = CreateTimer()
        TimerStart(timer, 13, false, Skill_Over)
        A205_Timer[index] = timer
    end
    GroupClear(unitG)
    DestroyGroup(unitG) 
end

function A205_Action(realAtker)
    japi.EXSetEventDamage(0)
    local index = IsInTable(realAtker, Tower_ALL)
    local level = GetUnitAbilityLevel(realAtker, GetId('A205'))
    local addCount = 0
    if(1 == level) then
        addCount = 20
    elseif(2 == level) then
        addCount = 30
    elseif(3 == level) then
        addCount = 40
    elseif(4 == level) then
        addCount = 50
    elseif(5 == level) then
        addCount = 60
    elseif(6 == level) then
        addCount = 70
    end
--[[     if(Has_A_Item(realAtker)) then
        addCount = addCount + 10
    end  ]]
    if(nil == A205_Count[index]) then
        A205_Count[index] = 0
    end
    -- 无尽下小兵减半下双倍
    if (1 == Game_Mode) then
        addCount = addCount * 2
    end
    local atk = GetUnitState(realAtker, ConvertUnitState(0x12))
    SetUnitState(realAtker, ConvertUnitState(0x12), atk + addCount)
    A205_Count[index] = A205_Count[index] + addCount
end