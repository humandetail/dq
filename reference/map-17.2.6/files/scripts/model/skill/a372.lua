A372_TempArr = {}

local japi = require "jass.japi"

function A372_Action(unit, skillID)
    local index = GetUnitUserData(unit)
    local level = GetUnitAbilityLevel(unit, skillID)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local unitG = CreateGroup()
    if nil == A372_TempArr[index] then
        A372_TempArr[index] = {}
    end

    local UnitId = GetId("b235")
    if GetUnitTypeId(unit) == GetId("E036") then
        UnitId = GetId("b236")
    end
    --皮肤
    if GetUnitTypeId(unit) == GetId("G335") then
        UnitId = GetId("b237")
    end
    --皮肤变身
    if GetUnitTypeId(unit) == GetId("E037") then
        UnitId = GetId("b238")
    end


    local point = GetUnitLoc(unit)
    local fensheng = CreateUnitAtLoc(GetOwningPlayer(unit), UnitId, point, 270)
    A372_Add_Arr(index, fensheng)
    if Has_A_Item(unit) then
        fensheng = CreateUnitAtLoc(GetOwningPlayer(unit), UnitId, point, 270)
        A372_Add_Arr(index, fensheng)
    end
    local x_add
    local y_add
    local flage_num
    local atk
    local maxlife
    local atkSpeed

    for i,v in pairs(A372_TempArr[index]) do
         x_add = GetRandomInt(100, 300)
         y_add = GetRandomInt(100, 300)
         flage_num = GetRandomInt(1, 4)
        if 1 == flage_num then
            x_add = x_add
            y_add = y_add
        elseif 2 == flage_num then
            x_add = -x_add
            y_add = y_add
        elseif 3 == flage_num then
            x_add = x_add
            y_add = -y_add
        elseif 4 == flage_num then
            x_add = -x_add
            y_add = -y_add
        end
    
        SetUnitPosition(v, loc_x + x_add, loc_y + y_add)
        --生存几秒
        UnitApplyTimedLife(v, GetId("B274"), 20)
        CreateEffAtLoc("T1572.MDX", GetUnitLoc(v), 1, 2)
    
        --UnitBeComeEventHandler(unit, v) UNIT_STATE_MAX_LIFE  UNIT_STATE_LIFE
        atk = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
        maxlife = GetUnitState( unit, UNIT_STATE_MAX_LIFE)
        atkSpeed = GetUnitState(unit, ConvertUnitState(0x51))
        SetUnitState(v, UNIT_STATE_MAX_LIFE, maxlife)
        SetUnitState(v, UNIT_STATE_LIFE, maxlife)
        SetUnitState(v, ConvertUnitState(0x12), atk)
        SetUnitUserData(v, index)
        SetUnitState( v, ConvertUnitState(0x51), atkSpeed)
        if(2 ~= Game_Mode) then
            japi.EXSetUnitMoveType( v, 0x01 )
        end
    
    
        level = GetUnitAbilityLevel(unit, GetId("A371"))
        if 0 < level then
    
            UnitAddAbility(v, GetId("A371"))
            SetUnitAbilityLevel(v, GetId("A371"), level)
            UnitMakeAbilityPermanent( v, true, GetId("A371") )
        end

    end


    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
    local defUnit
    local temp 
    for _ in _loop_() do
        --使用单元组的第一个
        defUnit = FirstOfGroup(unitG)
        --不满足条件就么了
        if (nil == defUnit) then break end
        --已经用完的移出单元组
        GroupRemoveUnit(unitG, defUnit)
        --IsUnitOwnedByPlayer鉴定True则是敌人 反之则是友军 且不是目标
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then 
            SetRealDamage( unit, defUnit, GetUnitState(defUnit, UNIT_STATE_LIFE) * 0.1 )
            temp = CreateTempAndSetAbilityLv( GetOwningPlayer(unit), GetUnitLoc(defUnit), 0, 'T583', 1, 1 )
            IssuePointOrderLoc( temp, "clusterrockets", GetUnitLoc(fensheng))
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG) 


end

function A372_Add_Arr(index, tempUnit)
    if -1 == IsInTable(tempUnit, A372_TempArr[index]) then
        AddArrAny(A372_TempArr[index],tempUnit)
    end
end
function A372_Remove_Arr(deathUnit)
    local index = GetUnitUserData(deathUnit)
    if nil ~= A372_TempArr[index] then
        local flag_index = IsInTable(deathUnit, A372_TempArr[index])
        if -1 ~= flag_index then
            A372_TempArr[index][flag_index] = nil
        end
    end
end

function A372_SetDamage(realAtker)
    local level = GetUnitAbilityLevel(realAtker, GetId('A372'))
    local data = 0.4 + 0.1 * level
    japi.EXSetEventDamage(japi.GetEventDamage(0) * data)
end

function A372_end(unit)
    local index = GetUnitUserData(unit)
    if nil ~= A372_TempArr[index] then
        for i, v in pairs(A372_TempArr[index]) do
            RemoveUnit(v)
        end
        A372_TempArr[index] = nil
    end
end