local A180_defUnit = {}
local A180_timer = {}
local A180_FirstTimer = {}
local A180_unit = {}
local A180_i = {}
local A180_temp = {}
local A180_ATK = {}
local A180_turn = {}
A180_Dur = {}

local function A180_Hander(index)
    local unit = Tower_ALL[index]
    local temp = A180_temp[index]
    local ATK = A180_ATK[index] 
    if(nil == A180_i[index]) then
        A180_i[index] = 1
    end
    local defUnit = A180_defUnit[index][A180_i[index]]
    if(A180_i[index] > #A180_defUnit[index]) then
        local timer = A180_timer[index]
        if(nil ~= timer) then
            DestroyTimer(timer)
        end
        if(nil ~= temp) then
            RemoveUnit(temp)
        end
        if(nil ~= unit) then
            SetUnitPositionLoc(unit, A180_unit[index])
            SetUnitState( unit, ConvertUnitState(0x25), GetUnitState( unit, ConvertUnitState(0x25)) + ATK)
            SetUnitState( unit, ConvertUnitState(0x51), GetUnitState( unit, ConvertUnitState(0x51) ) - 5 )
            SetUnitVertexColor(unit, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(100))
            local A180_Addeff = 'T012'
            if (true == TxShow and GetUnitTypeId(unit) == GetId('G065')) then
                A180_Addeff = 'T020'
            end
            UnitRemoveAbility( unit, GetId(A180_Addeff) )
            SetUnitTurnSpeed( unit, A180_turn[index] )
        end
        A180_i[index] = nil
        A180_ATK[index] = nil
        A180_Dur[index] = nil
        A180_temp[index] = nil
        A180_unit[index] = nil
        A180_timer[index] = nil
        A180_defUnit[index] = nil
        A180_turn[index] = nil
        return
    end
    if(nil ~= unit and nil ~= defUnit) then
        local randomPos = Location(GetUnitX(defUnit) + GetRandomInt(10, 50), GetUnitY(defUnit) + GetRandomInt(10, 50))
        if (true == TxShow and GetUnitTypeId(unit) == GetId('G065')) then
            CreateEffByUnit("AZ_heroEmber_T1.mdx", defUnit, "chest")
        end
        SetUnitPositionLoc(unit, randomPos)
        SetUnitFacing( unit, AngleBetweenPoints(randomPos, GetUnitLoc(defUnit)) )
        IssueTargetOrder( unit, "attack", defUnit )
    end
    -- DisplayTextToForce(GetPlayersAll(), "火猫击单位")
    A180_i[index] = A180_i[index] + 1
end

local function A180_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A180_timer)
    A180_Hander(index)
end

local function A180_firstAttack()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A180_FirstTimer)
    DestroyTimer(timer)
    A180_Hander(index)
    A180_FirstTimer[index] = nil
end

function A180_Action(skillTarLoc)
    local unit = GetTriggerUnit()
    local index = GetUnitUserData(unit)
    local Point_unit = GetUnitLoc(unit)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local defUnit
    if (-1 ~= IsInTable(unit, A180_Dur)) then return end
    local A180_Lv = GetUnitAbilityLevel(unit, GetId('A180'))
    local A180_Range = 350
    if(1 == A180_Lv) then
        A180_Range = 350
    elseif (2 == A180_Lv) then
        A180_Range = 400
    elseif (3 == A180_Lv) then
        A180_Range = 450
    elseif (4 == A180_Lv) then
        A180_Range = 500
    elseif (5 == A180_Lv) then
        A180_Range = 550
    elseif (6 <= A180_Lv) then
        A180_Range = 600
    end
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, A180_Range, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then 
            local defUnitArr = A180_defUnit[index]
            if(nil == defUnitArr) then
                defUnitArr = {}
            end
            AddArrAny(defUnitArr, defUnit)
            A180_defUnit[index] = defUnitArr
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    while(1020 > loc_x) do
        loc_x = loc_x + 500
    end
    if (nil == A180_defUnit[index]) then return end
    local ATK = GetUnitState( unit, ConvertUnitState(0x25)) - 0.3
    local timer = CreateTimer()
    TimerStart(timer, 0.25, true, A180_end)
    SetUnitState( unit, ConvertUnitState(0x25), 0.3 )
    SetUnitState( unit, ConvertUnitState(0x51), GetUnitState( unit, ConvertUnitState(0x51) ) + 5 )
    SetUnitVertexColor(unit, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(50))
    local A180_HuoMao = "q036"
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G065')) then
        A180_HuoMao = "q043"
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), Point_unit, 0, 'T187', 1, 10,A180_HuoMao )
    SetUnitVertexColor(temp, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(50))
    local A180_Addeff = 'T012'
    if (true == TxShow and GetUnitTypeId(unit) == GetId('G065')) then
        A180_Addeff = 'T020'
    end
    UnitAddAbility( unit, GetId(A180_Addeff) )
    A180_i[index] = nil
    A180_ATK[index] = ATK
    A180_Dur[index] = unit
    A180_temp[index] = temp
    A180_timer[index] = timer
    A180_unit[index] = Point_unit
    A180_turn[index] = GetUnitTurnSpeed( unit )
    SetUnitTurnSpeed( unit, 1.00 )

    timer = A180_FirstTimer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.01,false, A180_firstAttack)
    A180_FirstTimer[index] = timer
    --A180_Hander(index)
end
