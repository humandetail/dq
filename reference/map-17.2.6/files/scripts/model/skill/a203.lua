


local function A203_Copy(UnitG, maxNum)
    local index = 0
    local loc_X
    local loc_Y
    local unit
    local defUnit
    for _ in _loop_() do
        defUnit = FirstOfGroup(UnitG)
        if (nil == defUnit or maxNum <= index) then break end
        GroupRemoveUnit(UnitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and false == UnitIsHero(defUnit) and false == IsShopBoss(v) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            index = index + 1
            loc_X = GetUnitX(defUnit)
            loc_Y = GetUnitY(defUnit)
            unit = CreateUnit(Player(11), GetUnitTypeId(defUnit), loc_X, loc_Y, 0)
            SetUnitVertexColor(unit, PercentTo255(255), PercentTo255(255), PercentTo255(255), PercentTo255(50))
            SetUnitUserData(unit, GetUnitUserData(defUnit))
            UnitApplyTimedLife(unit, GetId("BHwe"), 10)
            SetUnitState( unit, UNIT_STATE_MAX_LIFE, GetUnitState(defUnit, UNIT_STATE_MAX_LIFE) / 3 )
            SetUnitState( unit, UNIT_STATE_LIFE, GetUnitState(unit, UNIT_STATE_MAX_LIFE))
            MonKeepMove(unit)
            RemoveGuardPosition(unit)
            CreateDamageTrig(unit, -1)
        end
    end
end

local function A203_Slow(UnitG, unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T259', 1, 1)
    local defUnit
    for _ in _loop_() do
        defUnit = FirstOfGroup(UnitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(UnitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            IssueTargetOrder( temp, "slow", defUnit )
        end
    end
end


function A203_Action(unit,skillTarLoc)
    local UnitG = CreateGroup()
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local level = GetUnitAbilityLevel(unit,GetId('A203'))
    local range = 0
    local maxNum = 0
    if 1 == level then
        range = 420
        maxNum = 5
    elseif 2 == level then
        range = 440
        maxNum = 6
    elseif 3 == level then
        range = 460
        maxNum = 7
    elseif 4 == level then
        range = 480
        maxNum = 8
    elseif 5 == level then
        range = 500
        maxNum = 9
    elseif 6 == level then
        range = 520
        maxNum = 10
    end
    GroupEnumUnitsInRange(UnitG, loc_x, loc_y, range, nil)
    if 0 == Game_Mode then
        A203_Copy(UnitG, maxNum)
    else
        A203_Slow(UnitG, unit)
    end
    GroupClear(UnitG)
    DestroyGroup(UnitG)
end