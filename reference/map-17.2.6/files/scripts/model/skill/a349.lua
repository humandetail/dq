

local A349_Defunit_Arr = {}
local A349_Timer = {}
local A349_Num = {}
local A349_Unit = {}
local A349_Damage_Arr = {}

local function A349_end(index)
    if nil ~= A349_Timer[index] then
        DestroyTimer(A349_Timer[index])
    end
    A349_Timer[index] = nil
    A349_Defunit_Arr[index] = nil
    A349_Damage_Arr[index] = nil
    A349_Unit[index] = nil
    A349_Num[index] = nil
end

local function A349_Level_Data(level)
    local data = 0.01
    if 1 == level then
        data = 0.01
    elseif 2 == level then
        data = 0.02
    elseif 3 == level then
        data = 0.03
    elseif 4 == level then
        data = 0.04
    elseif 5 == level then
        data = 0.05
    elseif 6 == level then
        data = 0.06
    end
    return data
end

local function A349_GetDamageFlag(unit)                                                                 -- 0.008是0.01的 80%
    local damageFlag = math.ceil(GetUnitState(unit, UNIT_STATE_LIFE) * 100 / GetUnitState(unit, UNIT_STATE_MAX_LIFE))*0.008
    return damageFlag
end

local function A349_Loop_Damage()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A349_Timer)
    local unit = A349_Unit[index]
    local damage = A349_Damage_Arr[index]
    local level = GetUnitAbilityLevel(unit, GetId('A349')) 
    local data = A349_Level_Data(level)
    if 1 == Game_Mode and Has_A_Item(unit) then
        data = data * 2.5
    end
    if nil == A349_Num[index] then
        A349_Num[index] = 0
    end
    A349_Num[index] = A349_Num[index] + 1
    local damageFlag = A349_GetDamageFlag(unit)


    if nil ~= A349_Defunit_Arr[index] then
		for i, v in pairs(A349_Defunit_Arr[index]) do
            if nil ~= v and 0 < GetUnitState(v, UNIT_STATE_LIFE) then
                SetPhyDamage( unit, v, (damage + GetUnitState(v, UNIT_STATE_LIFE) * data)*damageFlag )
            end
		end
    end

    if 2 <= A349_Num[index] then
        A349_end(index)
    end
end

function A349_Action(unit)
    local index = GetUnitUserData(unit)
    local unitG = CreateGroup()
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local loc = GetUnitLoc(unit)
    local defUnit
    local skillid = "T331"
    if GetUnitTypeId(unit) == GetId('G328') then
        skillid = "T334"
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), loc, 0, skillid, 1, 1 )--T331
    local level = GetUnitAbilityLevel(unit, GetId('A349'))
    local data = A349_Level_Data(level)

    if 1 == Game_Mode and Has_A_Item(unit) then
        data = data * 2.5
        level = level * 2
    end
    local damage = GetHeroStr(unit, true) * level 
    A349_Damage_Arr[index] = damage
    if nil == A349_Defunit_Arr[index] then
        A349_Defunit_Arr[index] = {}
    end

    local damageFlag = A349_GetDamageFlag(unit)
  
    
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    --遍历这个单元组
    for _ in _loop_() do
        --使用单元组的第一个
        defUnit = FirstOfGroup(unitG)
        --不满足条件就么了
        if (nil == defUnit) then break end
        --已经用完的移出单元组
        GroupRemoveUnit(unitG, defUnit)
        --IsUnitOwnedByPlayer鉴定True则是敌人 反之则是友军 且不是目标      AddArrAny( TaskReward_Items[index], itemID )
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) == true and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            IssueTargetOrder( temp, "thunderbolt", defUnit )
            SetPhyDamage( unit, defUnit, (damage + GetUnitState(defUnit, UNIT_STATE_LIFE) * data)*damageFlag )
            AddArrAny( A349_Defunit_Arr[index], defUnit )
        end
    end
    --清空和删掉单元组
    GroupClear(unitG)
    DestroyGroup(unitG)  

    local timer = A349_Timer[index]
    if nil ~= timer then
        A349_end(index)
    end
    timer = CreateTimer()
    TimerStart(timer, 1, true, A349_Loop_Damage)
    A349_Timer[index] = timer
    A349_Unit[index] = unit
end

function A349_Dead(unit)
    local index = GetUnitUserData(unit)
    A349_end(index)
end