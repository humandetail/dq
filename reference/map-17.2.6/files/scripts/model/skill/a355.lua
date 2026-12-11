

local function A355_AddOver(defUnit_Arr, num)
    if nil == defUnit_Arr or 0 >= GetArrRealLen( defUnit_Arr ) or nil == num then return end
    for i, defUnit in pairs(defUnit_Arr) do
        if nil ~= defUnit and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE) then
            SetUnitState( defUnit, ConvertUnitState(0x51), GetUnitState( defUnit, ConvertUnitState(0x51)) - num )
            UnitRemoveAbility( defUnit, GetId('T576'))
        end
    end
end

function A355_Action(unit, skillID)
--[[     CreateEffByUnit("Abilities\\Weapons\\PhoenixMissile\\Phoenix_Missile_mini.mdl", unit, "hand left", 8)
    CreateEffByUnit("Abilities\\Weapons\\PhoenixMissile\\Phoenix_Missile_mini.mdl", unit, "hand right", 8) ]]

    local index = GetUnitUserData(unit)
    local unitG = CreateGroup()
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local defUnit
    local defUnit_Arr = {}
    local num = GetUnitAbilityLevel(unit, GetId('A355')) * 0.1 + 0.4
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
    --遍历这个单元组
    for _ in _loop_() do
        --使用单元组的第一个
        defUnit = FirstOfGroup(unitG)
        --不满足条件就么了
        if (nil == defUnit) then break end
        --已经用完的移出单元组
        GroupRemoveUnit(unitG, defUnit)
        if IsUnitOwnedByPlayer(defUnit, Player(11)) == false and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE) and false == IsWorker(defUnit) and false == IsBOX(defUnit) then
            SetUnitState( defUnit, ConvertUnitState(0x51), GetUnitState( defUnit, ConvertUnitState(0x51)) + num )
            UnitAddAbility(defUnit, GetId("T576"))
            UnitMakeAbilityPermanent(defUnit, true, GetId("T576"))
            AddArrAny(defUnit_Arr, defUnit)
        end
    end
    delayTimeRunFunc( A355_AddOver, 8, {defUnit_Arr, num})
    --清空和删掉单元组
    GroupClear(unitG)
    DestroyGroup(unitG)  
end