
local A290_Timer = {}
local A290_Number = {} 

local function time_rate()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A290_Timer)
    local unit = Tower_ALL[index]
    A290_Number[index] = A290_Number[index] + 1
    local speed = 10

    if A290_Number[index] > 40 then
        SetUnitFlyHeight( unit, GetUnitDefaultFlyHeight(unit), 0.00 )
        DestroyTimer(timer)
        A290_Number[index] = nil
        A290_Timer[index] = nil
        return
    elseif A290_Number[index] > 20 then
        speed = -speed
    end
    SetUnitFlyHeight( unit, GetUnitFlyHeight(unit) + speed, 0 )
end

local function A290_RemoveEff(unit)
    UnitRemoveAbility( unit, GetId("T515"))
end

function A290_Action(unit)
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A290'))
    SetUnitAnimationByIndex( unit,6)
    --因为删除光环要3秒时间所以写了7秒实际是10秒
    --local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T515', level, 7,"q001")

    UnitAddAbility(unit,GetId("T515"))
    UnitMakeAbilityPermanent( unit, true, GetId("T515") )
    SetUnitAbilityLevel(unit, GetId("T515"),level)
    delayTimeRunFunc(A290_RemoveEff,10,{unit})

    local timer = CreateTimer()
    TimerStart(timer, 0.01, true, time_rate)
    A290_Timer[index] = timer
    A290_Number[index] = 0
end