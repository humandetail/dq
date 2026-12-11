A063_Timer = {}
A063_Units = {} 
function A063_Action(skillID)
    local unit = GetTriggerUnit()
    local index = IsInTable(unit, Tower_ALL)
    local point = GetUnitLoc(unit)
    local timer = A063_Timer[index]

    if(nil ~= timer) then
        DestroyTimer(timer)
        UnitRemoveAbility(unit, GetId('T584'))
    end

    local skillLv = GetUnitAbilityLevel(unit, skillID)
    UnitAddAbility( unit, GetId('T584') )
    SetUnitAbilityLevel(unit, GetId('T584'), skillLv)


    timer = CreateTimer()
    TimerStart(timer, 12, false, A063_Time_Over)
    A063_Timer[index] = timer
    A063_Units[index] = unit
    SetUnitColor(unit,PLAYER_COLOR_RED)
end

function A063_Time_Over( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A063_Timer)
    local unit = A063_Units[index]
    if(-1 ~= index and nil ~= unit)
    then
        SetUnitColor(unit,PLAYER_COLOR_BLUE)
    end
    UnitRemoveAbility(unit, GetId('T584'))
    DestroyTimer(timer)
    A063_Timer[index] = nil
    A063_Units[index] = nil
end



