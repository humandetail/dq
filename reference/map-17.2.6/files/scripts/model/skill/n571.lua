local N571_Timer = {}
local N571_DefUnit = {}
function N571_Action(unit)
    local index = IsInTable(unit, N571_DefUnit)
    if(index == -1)then
        index = AddArrUnit(N571_DefUnit,unit)
    end
    local duration = 6   --buff持续时间
    local timer = N571_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, duration, false, N571_Timer_Over)
    N571_Timer[index] = timer
    UnitAddAbility(unit,GetId('N572'))
    SetUnitAbilityLevel(unit, GetId('N572'), 1)
    CreateEffByUnit("FengXingEff.mdx", unit, "chest", duration)
  --  DisplayTextToForce(GetPlayersAll(), "风行步启动")
end

function N571_Timer_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N571_Timer)
    local unit = N571_DefUnit[index]
    UnitRemoveAbility( unit, GetId('N572'))
    DestroyTimer(timer)
    N571_Timer[index] = nil
  --  DisplayTextToForce(GetPlayersAll(), "风行步消失")
end