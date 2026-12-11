local A195_Timer = {}
function A195_buff_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A195_Timer)
    local unit = Tower_ALL[index]
    UnitRemoveAbility(unit, GetId('T216'))
    UnitRemoveAbility(unit, GetId('T398'))
    DestroyTimer(timer)
    A195_Timer[index] = nil
end

function A195_Action(unit)
    local index = GetUnitUserData(unit)
    local Lv = GetUnitAbilityLevel(unit, GetId('A195'))
    --伤害在DataA
    if(GetUnitTypeId(unit) == GetId('G111')) then
        UnitAddAbility(unit, GetId("T398"))
        SetUnitAbilityLevel(unit, GetId("T398"),Lv)
    else
        UnitAddAbility(unit, GetId("T216"))
        SetUnitAbilityLevel(unit, GetId("T216"),Lv)
    end


    local timer = A195_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 3.1, false, A195_buff_end)
    A195_Timer[index] = timer
end
