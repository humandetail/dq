local A295_timer = {}

local A295_UnitIndex = {}
local A295_DefUnit = {}
local A295_DefTimer = {}

local function A295_end(index)
    local timer = A295_timer[index]
    if(nil ~= timer)then
        DestroyTimer(timer)
    end
    A295_timer[index] = nil
    local defUnit
    local defTimer
    for i, v in pairs(A295_UnitIndex) do
        if index == v then
            defUnit = A295_DefUnit[i]
            UnitRemoveAbility(defUnit,GetId('T476'))
            A295_DefUnit[i] = nil
            A295_UnitIndex[i] = nil

            defTimer = A295_DefTimer[index]
            if(nil ~= defTimer)then
                DestroyTimer(timer)
            end
            A295_DefTimer[index] = nil
        end
    end
end
 
local function A295_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A295_timer)
    A295_end(index)
end

local function A295_time_clean()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A295_DefTimer)
    A295_DefTimer[index] = nil
end

function A295_SetDamage(defUnit)
    --DisplayTextToForce(GetPlayersAll(), "进来了")
    local index = IsInTable(defUnit,A295_DefUnit)
    if -1 == index then
        return
    end
    local timer = A295_DefTimer[index]
    if nil ~= timer then
        return
    end
    timer = CreateTimer()
    TimerStart(timer, 1, false, A295_time_clean)
    A295_DefTimer[index] = timer
    
    local unitIndex = A295_UnitIndex[index]
    local unit = Tower_ALL[unitIndex]

    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, "T477", 1, 1)
    SetUnitUserData(temp, unitIndex)
    IssueTargetOrder(temp, "thunderbolt", defUnit)
    local iceLv = GetUnitAbilityLevel(unit, GetId('A285'))
    if 0 < iceLv then
        local damage = 1300 + 500 * iceLv
        SetRealDamage( unit, defUnit, damage )
    end
end 

function A295_Action(unit,defUnit)
    local index = GetUnitUserData(unit)

    local skinType
    local iceLv
    local thunderLv
    local fireLv
    skinType,iceLv,thunderLv,fireLv = GetBallLvToUnit(unit)
    
    local timer = A295_timer[index]
    if nil ~= timer then
        A295_end(index)
    end

    local range = 200 + iceLv * 30
    local durTime = 3 + iceLv
    local damage = 1200 + 500 * iceLv
    local EnemyUnit
    local unitIndex
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, GetUnitX(defUnit), GetUnitY(defUnit), range, null)
    for _ in _loop_() do
        EnemyUnit = FirstOfGroup(unitG)
        if (nil == EnemyUnit) then break end
        GroupRemoveUnit(unitG, EnemyUnit)
        if IsUnitOwnedByPlayer(EnemyUnit, Player(11)) and 0 < GetUnitState(EnemyUnit, UNIT_STATE_LIFE) and 0 >= GetUnitAbilityLevel(EnemyUnit, GetId('T476'))  then
            if true == TxShow then
                if 1 == skinType then
                    CreateEffByUnit("Hero_Invoker_N3S_Y_Target.MDX", EnemyUnit, "overhead", durTime,2)
                else
                    CreateEffByUnit("Abilities\\Weapons\\SpiritOfVengeanceMissile\\SpiritOfVengeanceMissile.mdl", EnemyUnit, "overhead", durTime,2)
                end
            end
            UnitAddAbility(EnemyUnit, GetId('T476'))
            UnitMakeAbilityPermanent( EnemyUnit, true, GetId('T476'))
            unitIndex = AddArrAny(A295_DefUnit, EnemyUnit)
            A295_UnitIndex[unitIndex] = index
            A295_SetDamage(EnemyUnit)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    timer = CreateTimer()
    TimerStart(timer, durTime, false, A295_time_end)
    A295_timer[index] = timer
end