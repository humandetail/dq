local A202_Timers = {}
local A202_Damage = {}
local A202_Effects = {}
local A202_TimerEnd = {}
local A202_Unit = {}
local A202_DefUnit = {}
A202_Tar_Unit = {}

local function A202_time_End(index)
    local unit = Tower_ALL[index]
    local timer = A202_Timers[index]
    local Frequency_timer = A202_TimerEnd[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    if nil ~= Frequency_timer then
        DestroyTimer(Frequency_timer)
    end
    if nil ~= A202_Effects[index] then
        DestroyEffect(A202_Effects[index])
    end
    A202_Timers[index] = nil
    A202_Damage[index] = nil
    A202_TimerEnd[index] = nil
    A202_Unit[index] = nil
    A202_Effects[index] = nil
    A202_DefUnit[index] = nil
end

local function A202_Frequency_End()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A202_TimerEnd)
    A202_time_End(index)
end

local function A202_time_loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A202_Timers)
    local damage = A202_Damage[index]
    local defUnit = A202_DefUnit[index]
    local unit = A202_Unit[index]
    if nil == unit or nil == defUnit then
        A202_time_End(index)
        return
    end
    local loc_X = GetUnitX(defUnit)
    local loc_Y = GetUnitY(defUnit)
    SetMagicDamagePoint( unit,0,600,loc_X,loc_Y,damage )
end

function A202_Action(unit,defUnit)
    --只跟智能施法相关的逻辑----
    local indexUnit = GetUnitUserData(unit)
    A202_Tar_Unit[indexUnit] = defUnit
    ---------end-----------------

    local index = IsInTable(defUnit, A202_DefUnit)
    if -1 ~= index then
        A202_time_End(index)
    end
    index = AddArrAny(A202_DefUnit, defUnit)
    local timer
    local timer_End
    local level = GetUnitAbilityLevel(unit,GetId('A202'))
    local damage = 0
    if 1 == level then
        damage = 400
    elseif 2 == level then
        damage = 600
    elseif 3 == level then
        damage = 800
    elseif 4 == level then
        damage = 1000
    elseif 5 == level then
        damage = 1200
    elseif 6 == level then
        damage = 1400
    end
    if(Has_A_Item(unit)) then
        local HeroInt = GetHeroInt(unit, true)
        damage = damage + HeroInt
    end
    timer = CreateTimer()
    timer_End = CreateTimer()

    A202_Damage[index] = damage / 5
    A202_Unit[index] = unit
    A202_Timers[index] = timer
    A202_TimerEnd[index] = timer_End
    A202_Effects[index] = CreateEffByUnit("newsoularmor.mdx", defUnit, "chest", 10)

    TimerStart(timer,0.2,true,A202_time_loop)
    TimerStart(timer_End,10,false,A202_Frequency_End)
end