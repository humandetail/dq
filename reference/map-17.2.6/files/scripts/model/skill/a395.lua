A395_Timer = {}
A395_Units = {} 
--无光之盾
function A395_Action(unit, skillID)
    local index = IsInTable(unit, Tower_ALL)
    local timer = A395_Timer[index]

    if(nil ~= timer) then
        DestroyTimer(timer)
        UnitRemoveAbility(unit, GetId('T720'))
    end

    local skillLv = GetUnitAbilityLevel(unit, skillID)
    UnitAddAbility( unit, GetId('T720') )
    SetUnitAbilityLevel(unit, GetId('T720'), skillLv)

    timer = CreateTimer()
    TimerStart(timer, 15, false, A395_Time_Over)
    A395_Timer[index] = timer
    A395_Units[index] = unit
    SetUnitColor(unit,PLAYER_COLOR_RED)
end

function A395_Time_Over( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A395_Timer)
    local unit = A395_Units[index]
    if(-1 ~= index and nil ~= unit)
    then
        SetUnitColor(unit,PLAYER_COLOR_BLUE)
    end
    UnitRemoveAbility(unit, GetId('T720'))
    DestroyTimer(timer)
    A395_Timer[index] = nil
    A395_Units[index] = nil
end


