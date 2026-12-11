
local N541_Unit = {}
local N541_Timer = {}

local function time_end( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N541_Timer)
    local unit = N541_Unit[index]
    DestroyTimer(timer)
    PauseUnit( unit, false )
    UnitRemoveAbility( unit, GetId('T069') )
    N541_Unit[index] = nil
    N541_Timer[index] = nil
end

function N541_Damage(defUnit, attacker)
    if(IsUnitType(attacker, UNIT_TYPE_MAGIC_IMMUNE) or -1 ~= IsInTable(attacker, N540_Unit)) then
        return
    end
    UnitAddAbility( attacker, GetId('T069') )
    PauseUnit( attacker, true )
    local index = IsInTable(attacker, N541_Unit)
    if(-1 ~= index) then
        return
    end
    index = AddArrAny(N541_Unit, attacker)
    local timer = CreateTimer()
    TimerStart(timer, 1, false, time_end)
    N541_Timer[index] = timer
end