local i330_Timers = {}

local function i330_time_loop() 
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i330_Timers)
    local unit = Tower_ALL[index]
    local maxLife = GetUnitState(unit, UNIT_STATE_MAX_LIFE)
    local damage = math.floor(0.4 * maxLife)
    SetPhyDamagePoint(unit,0,600,GetUnitX(unit),GetUnitY(unit),damage)
end

function i330_Action(unit)
    local index = GetUnitUserData(unit)
    local timer = i330_Timers[index]
    if(timer ~= nil) then
        return
    end
    timer = CreateTimer()
    i330_Timers[index] = timer
    TimerStart(timer, 1, true, i330_time_loop)
    --I277是自己身上的特效，I282是敌人身上的特效
    UnitAddAbility(unit,GetId("I277"))
    UnitMakeAbilityPermanent( unit, true, GetId("I277") )
    if(true == TxShow) then
        UnitAddAbility(unit,GetId("I282"))
        UnitMakeAbilityPermanent( unit, true, GetId("I282") )
    end
end

function  i330_Close(unit)
    local index = GetUnitUserData(unit)
    local timer = i330_Timers[index]
    UnitRemoveAbility( unit, GetId('I277'))
    UnitRemoveAbility( unit, GetId('I282'))
    if(timer ~= nil) then
        DestroyTimer(timer)
        i330_Timers[index] = nil
        --DisplayTextToForce(GetPlayersAll(), "丢弃")
    end
end


