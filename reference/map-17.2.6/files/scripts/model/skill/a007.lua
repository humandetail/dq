A007_timers = {}
A007_units = {}

function A007_Action1()
    local atkUnit = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    if(0 >= GetUnitState(defUnit, UNIT_STATE_LIFE))
    then
        return
    end
    local time = 0
    if(UnitIsHero(defUnit) == true)
    then
        time = 0.2
    else
        time = 1
    end
    local index = IsInTable(defUnit, A007_units)
    local timer
    if(-1 ~= index and IsUnitPaused(defUnit))
    then
        --timer = A007_timers[index]
        --TimerStart(timer, time, false, A007_time_end)
        return
    end
    --改变单位颜色为灰色
    SetUnitVertexColor(defUnit, 96, 96, 96, 255)
    --设置单位动画播放速度
    SetUnitTimeScale(defUnit, 0)
    --暂停单位
    PauseUnit( defUnit, true )

    local i = 1
    while(nil ~= A007_units[i] and 0 < GetUnitState(A007_units[i], UNIT_STATE_LIFE))
    do
        i = i + 1
    end
    
    timer = CreateTimer()
    TimerStart(timer, time, false, A007_time_end)
    A007_timers[i] = timer
    A007_units[i] = defUnit
    
    if(GetUnitTypeId(atkUnit) == GetId('G043') and true == TxShow) then
        CreateEffByUnit("AZ_ShuiJingShiHua.mdx", defUnit, "origin", time, 1)
        SetUnitVertexColor(defUnit, 255, 255, 255, 255)
    end
    --DisplayTextToForce(GetPlayersAll(), "石化："..i)
    --A007_time_start(timer)
end

function A007_time_start(timer)
	local trig = CreateTrigger()
	--call DisableTrigger(trig)
	TriggerRegisterTimerExpireEvent(trig, timer)
	TriggerAddAction(trig, A007_time_end)
	trig = nil
end

function A007_time_end()
    --local trig = GetTriggeringTrigger()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A007_timers)
    if(-1 ~= index and nil ~= A007_units[index])
    then
        local unit = A007_units[index]
        SetUnitVertexColor(unit, 255, 255, 255, 255)
        --设置单位动画播放速度
        SetUnitTimeScale(unit, 1)
        --继续单位
        PauseUnit( unit, false )
        --DisplayTextToForce(GetPlayersAll(), "解开："..index)
        A007_timers[index] = nil
        A007_units[index] = nil
    end
    
    --DestroyTrigger(trig)
    DestroyTimer(timer)
end

function A007_Get_probability()
    local level = GetUnitAbilityLevel(GetEventDamageSource(), GetId('A007'))
    if(2 == Game_Mode) then
        return 3
    end
    if(1 == level)
    then
        return 5
    elseif(2 == level)
    then
        return 6
    elseif(3 == level)
    then
        return 7
    elseif(4 == level)
    then
        return 8
    elseif(5 == level)
    then
        return 9
    elseif(6 == level)
    then
        return 12
    else
        return 0
    end
end