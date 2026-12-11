local A345_Timer = {}
local A345_Unit = {}
local A345_Num = {}
local A345_Study_Arr = {}

local A345_Num_Arr = {}

local function A345_Stop_AddLife(index)
    local timer = A345_Timer[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    A345_Num[index] = nil
    A345_Timer[index] = nil
    A345_Unit[index] = nil
end

local function A345_Add_life()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A345_Timer)
    local unit = A345_Unit[index]
    local num = GetUnitState(unit, UNIT_STATE_MAX_LIFE)*0.2
    SetUnitState(unit, UNIT_STATE_LIFE, GetUnitState(unit, UNIT_STATE_LIFE) + num)
    if nil == A345_Num[index] then
        A345_Num[index] = 0
    end
    A345_Num[index] = A345_Num[index]  + 1
    if 3 <= A345_Num[index]  then
        A345_Stop_AddLife(index)
    end
end

local function A345_Damage_Close(index)
    local timer = A345_Timer[index]
    if nil ~= timer then
        DestroyTimer(timer)
        A345_Timer[index] = nil
    end
    --回血 3秒回复60%最大生命值
    timer = CreateTimer()
    TimerStart(timer, 0.5, true, A345_Add_life)
    A345_Timer[index] = timer
end



--关闭腐臭
function A347_Action(unit)
    local index = GetUnitUserData(unit)
    local player = GetOwningPlayer(unit)
    local PlayerId = GetPlayerId(player)
    UnitAddAbility(unit, GetId('A348'))
    UnitRemoveAbility(unit, GetId('A348'))

    --去掉减速光环
    UnitRemoveAbility(unit, GetId('T335'))
    UnitRemoveAbility(unit, GetId('T336'))
    A345_Damage_Close(index)
end

local function A345_damage()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A345_Timer)
    local unit = A345_Unit[index]

    if GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.2 >= GetUnitState(unit, UNIT_STATE_LIFE) then
        IssueImmediateOrder( unit, "darkportal" )
        return
    end
    local loc = GetUnitLoc(unit)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local defUnit
    local damage = GetUnitState(unit, UNIT_STATE_LIFE) * (0.04 + GetUnitAbilityLevel(unit, GetId('A347')) * 0.01 )  
    SetUnitState(unit, UNIT_STATE_LIFE, GetUnitState(unit, UNIT_STATE_LIFE) - GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.05)

    SetPhyDamagePoint( unit, 0 ,800 ,loc_x,loc_y,damage )

    if GetUnitTypeId(unit) == GetId('G328') then
       CreateEffAtLoc("A345.mdl", loc, 2)

    else
        CreateEffAtLoc("Abilities\\Spells\\Orc\\LiquidFire\\Liquidfire.mdl", loc, 1.5, 2)
        CreateEffAtLoc("Abilities\\Spells\\Orc\\LiquidFire\\Liquidfire.mdl", loc, 1.5, 2)
        CreateEffAtLoc("Abilities\\Spells\\Orc\\LiquidFire\\Liquidfire.mdl", loc, 1.5, 2.5)
        CreateEffAtLoc("Abilities\\Spells\\Orc\\LiquidFire\\Liquidfire.mdl", loc, 1.5, 2.5)
    end
end

--开启腐臭
function A345_Action(unit)
    local index = GetUnitUserData(unit)
    local player = GetOwningPlayer(unit)
    local PlayerId = GetPlayerId(player)
    if GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.2 > GetUnitState(unit, UNIT_STATE_LIFE) then
        print_player(PlayerId,"血量大于20%才能开启")
        return
    end
    UnitAddAbility(unit, GetId('A346'))
    UnitRemoveAbility(unit, GetId('A346'))
    UnitMakeAbilityPermanent( unit, true, GetId("A347") )

    if GetUnitTypeId(unit) == GetId('G328') then
        --加个减速光环
        UnitAddAbility(unit, GetId('T336'))
        UnitMakeAbilityPermanent( unit, true, GetId("T336") )
 
     else
        --加个减速光环
        UnitAddAbility(unit, GetId('T335'))
        UnitMakeAbilityPermanent( unit, true, GetId("T335") )
     end

    local timer = CreateTimer()
    TimerStart(timer, 1, true, A345_damage)
    A345_Timer[index] = timer
    A345_Unit[index] = unit
end

function A345_Add_Str(realAtker, deathUnit)
    local index = GetUnitUserData(realAtker)
    local count = 1
    if UnitIsHero(deathUnit) then
        count = 5
    end
    if nil == A345_Num_Arr[index] then
        A345_Num_Arr[index] = 0
    end

    if  A345_Num_Arr[index] >= 1400 then
        return
    end

    A345_Num_Arr[index] = A345_Num_Arr[index] + count
    SetHeroStr( realAtker, GetHeroStr(realAtker, false) + count, false )
    
end

function A345_Dead(unit)
    local index = GetUnitUserData(unit)
    local timer = A345_Timer[index]
    if nil ~= timer then
        DestroyTimer(timer)
        A345_Timer[index] = nil
    end
    A345_Num[index] = nil
    A345_Unit[index] = nil
    A345_Num_Arr[index] = nil
    A345_Study_Arr[index] = nil
end

function A345_Study(skillUnit, skillType)
    local index = GetUnitUserData(skillUnit)
    if nil == A345_Study_Arr[index] then
        A345_Study_Arr[index] = 0
    end
    if A345_Study_Arr[index] >= 200 then
        return
    end
    local data = 30
    if 1 == GetUnitAbilityLevel(skillUnit, skillType) then
        data = 50
    end
    SetHeroStr( skillUnit, GetHeroStr(skillUnit, false) + data, false )
    A345_Study_Arr[index] = A345_Study_Arr[index] + data
end