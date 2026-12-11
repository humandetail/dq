local A335_Number = {}
local A335_Timers = {}
local A335_Point = {}
local A335_Own = {}
local A335_Monster = {}
A335_Tar_DefUnit = {}

local function A335_Arr(Arr,index)
    if(nil == Arr[index]) then
        local Brr = {}
        Arr[index] = Brr
    end
end

local function GetSkillLv(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A335'))
    if(GetUnitTypeId(unit) == GetId('G330') or GetUnitTypeId(unit) == GetId('G329')) then
        level = GetUnitAbilityLevel(unit, GetId('A358'))
    end
    return level
end

local function A335_Skill_Point(point, unit, tarUnitArr)
    local loc_x = GetLocationX(point)
    local loc_y = GetLocationY(point)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 400, null)
    local defUnit
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and false == IsUnitOwnedByPlayer(defUnit, Player(11))) then
            --给个技能
            UnitAddAbility( defUnit, GetId("T568") )
            SetUnitAbilityLevel(defUnit, GetId("T568"), GetSkillLv(unit))--GetUnitAbilityLevel(unit, GetId('A335'))
            UnitMakeAbilityPermanent( defUnit, true, GetId("T568") )
            if(IsInTable(defUnit, tarUnitArr) == -1)then
                --存入一个组里
                AddArrAny(tarUnitArr, defUnit)
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    local distance
    for i,v in pairs(tarUnitArr) do
        distance = DistanceBetweenPoints(point,GetUnitLoc(v))
        if(400 < distance)then
            --删除技能
            UnitRemoveAbility( v, GetId('T568'))
        end
    end
end

local function A335_Skill_Loop_End(index,Vestindex)
    local timer = A335_Timers[index][Vestindex]
    DestroyTimer(timer)
    for i,v in pairs(A335_Monster[index][Vestindex]) do
        --删除技能
        UnitRemoveAbility( v, GetId('T568'))
    end
    A335_Number[index][Vestindex] = nil
    A335_Timers[index][Vestindex] = nil
    A335_Point[index][Vestindex] = nil
    A335_Own[index][Vestindex] = nil
    A335_Monster[index][Vestindex] = nil
end

local function A335_Skill_Loop()
    local timer = GetExpiredTimer()
    local index = 0
    local Vestindex = 0
    for i,v in pairs(A335_Timers) do
        Vestindex = IsInTable(timer, A335_Timers[i])
        if(-1 ~= Vestindex) then
            index = i
            break
        end
    end
    local unit = A335_Own[index][Vestindex]
    local point = A335_Point[index][Vestindex]
    A335_Skill_Point(point,unit,A335_Monster[index][Vestindex])
    A335_Number[index][Vestindex] = A335_Number[index][Vestindex] + 1
    if (70 < A335_Number[index][Vestindex]) then 
        A335_Skill_Loop_End(index,Vestindex)
    end
end

function A335_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local number = 0
    A335_Arr(A335_Timers,index)
    A335_Arr(A335_Point,index)
    A335_Arr(A335_Number,index)
    A335_Arr(A335_Own,index)
    A335_Arr(A335_Monster,index)
    
    local Vestindex = IsInTable(skillTarLoc,A335_Point[index])
    if(-1 == Vestindex)then
        Vestindex = AddArrAny(A335_Point[index],skillTarLoc)
    end
    local timer = A335_Timers[index][Vestindex]
    if(nil ~= timer) then
        A335_Skill_Loop_End(index,Vestindex)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.1, true, A335_Skill_Loop)
    A335_Timers[index][Vestindex] = timer
    A335_Own[index][Vestindex] = unit
    A335_Number[index][Vestindex] = number
    A335_Monster[index][Vestindex] = {}
    local EffID = "magneticfield04.mdx"
    local scize = 0.5
    if(GetUnitTypeId(unit) == GetId('G329') or GetUnitTypeId(unit) == GetId('G330')) then
        EffID = "T2436.mdx"
        scize = 1.1
    end
    if(true == TxShow) then
        CreateEffAtLoc(EffID, skillTarLoc, 7, scize) 
    end
    A335_Tar_DefUnit[index] = skillTarLoc
end