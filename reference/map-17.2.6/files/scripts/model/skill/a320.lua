local A320_Timer = {}
local A320_defUnit = {}
local A320_group = {}
local A320_Own = {}

local function A320_Arr(Arr,index)
    if(nil == Arr[index]) then
        local Brr = {}
        Arr[index] = Brr
    end
end

local function A320_Skill_Loop_End(index,Vestindex)
    local timer = A320_Timer[index][Vestindex]
    DestroyTimer(timer)
    local temp = A320_group[index][Vestindex]
    UnitApplyTimedLife(temp, GetId("BHwe"), 0.01)
    A320_Timer[index][Vestindex] = nil
    A320_Own[index][Vestindex] = nil
    A320_group[index][Vestindex] = nil
    A320_defUnit[index][Vestindex] = nil
end

local function A320_Skill_Loop()
    local timer = GetExpiredTimer()
    local index = 0
    local Vestindex = 0
    for i,v in pairs(A320_Timer) do
        Vestindex = IsInTable(timer, A320_Timer[i])
        if(-1 ~= Vestindex) then
            index = i
            break
        end
    end
    local temp = A320_group[index][Vestindex]
    local loc_x = GetUnitX(temp)
    local loc_y = GetUnitY(temp) 
    local unit = A320_Own[index][Vestindex]
    local defUnit = A320_defUnit[index][Vestindex]
    local damage
    if(0 >= GetUnitState(defUnit, UNIT_STATE_LIFE))then
        damage = GetUnitAbilityLevel(unit, GetId('A320')) * (GetHeroInt(unit, true) + 100)
        SetMagicDamagePoint( unit,0,265,loc_x,loc_y,damage )
        A320_Skill_Loop_End(index,Vestindex)
        return
    end
    local distance = DistanceBetweenPoints(GetUnitLoc(temp),GetUnitLoc(defUnit))
    local angle = AngleBetweenPoints(GetUnitLoc(temp),GetUnitLoc(defUnit))
    if(5 <= distance)then
        SetUnitPositionLoc(temp,PolarProjectionBJ(GetUnitLoc(temp), 10, angle))
    else
        damage = GetUnitAbilityLevel(unit, GetId('A320')) * (GetHeroInt(unit, true) + 200)
        SetMagicDamagePoint( unit,0,400,loc_x,loc_y,damage )
        A320_Skill_Loop_End(index,Vestindex)
    end
end

function A320_Action(unit,defUnit)
    local index = GetUnitUserData(unit)
    local number = 0
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local point = GetUnitLoc(unit)
    local angle = AngleBetweenPoints(GetUnitLoc(unit),GetUnitLoc(defUnit))
    local tempname = 'q097'
    if(GetUnitTypeId(unit) == GetId('G117')) then
        tempname = 'q107'
    end
    local temp = CreateUnit( GetOwningPlayer(unit), GetId(tempname), loc_x, loc_y, angle)
    A320_Arr(A320_Timer,index)
    A320_Arr(A320_defUnit,index)
    A320_Arr(A320_group,index)
    A320_Arr(A320_Own,index)
    local Vestindex = IsInTable(temp,A320_group[index])
    if(-1 == Vestindex)then
        Vestindex = AddArrAny(A320_group[index],temp)
    end
    local timer = A320_Timer[index][Vestindex]
    if(nil ~= timer) then
        A320_Skill_Loop_End(index,Vestindex)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.02, true, A320_Skill_Loop)
    A320_Timer[index][Vestindex] = timer
    A320_defUnit[index][Vestindex] = defUnit
    A320_Own[index][Vestindex] = unit
end

function A320_AAA(unit,defUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, GetUnitX(unit), GetUnitY(unit), 700, null)
    local mon
    for _ in _loop_() do
        mon = FirstOfGroup(unitG)
        if (nil == mon) then break end
        GroupRemoveUnit(unitG, mon)
        if(IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE) and mon ~= defUnit) then 
            A320_Action(unit,mon)
            break
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end