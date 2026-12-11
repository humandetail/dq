local A296_timer = {}

local function A296_end(index) 
    local timer = A296_timer[index]
    if(nil ~= timer)then
        DestroyTimer(timer)
    end
    A296_timer[index] = nil
end

local function A296_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A296_timer)
    local unit = Tower_ALL[index]
    SetUnitVertexColor(unit, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(100))
    UnitRemoveAbility( unit, GetId('T478'))
    UnitRemoveAbility( unit, GetId('T485'))
    A296_end(index)
end

function A296_Action(unit)
    SetUnitVertexColor(unit, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(50))
    local index = GetUnitUserData(unit)
    local timer = A296_timer[index]
    if nil ~= timer then
        A296_end(index)
    end

    local skinType
    local iceLv
    local thunderLv
    local fireLv
    skinType,iceLv,thunderLv,fireLv = GetBallLvToUnit(unit)

    local timeFlag = 1
    if Has_A_Item(unit) then
        timeFlag = 2
    end
    local durTime = 5 + iceLv * timeFlag
    local levelname = 'T478'
    if 1 == skinType then
        levelname = 'T485'
        CreateEffByUnit("Hero_Invoker_N3S_V_Source.MDX", unit, "origin",durTime,2)
    end
    UnitAddAbility(unit, GetId(levelname))
    UnitMakeAbilityPermanent( unit, true, GetId(levelname) )
    SetUnitAbilityLevel(unit, GetId(levelname),iceLv)
    timer = CreateTimer()
    TimerStart(timer,durTime, false, A296_time_end)
    A296_timer[index] = timer
end