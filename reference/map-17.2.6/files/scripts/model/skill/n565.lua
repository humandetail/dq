local N565_Create_Max_Count
local N565_Create_Count
N565_Temps = nil
local N565_Unit
local function GetCount( level )
    return 10 + level
end

local function skill_end( )
    local timer = N565_Timer_Count
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = N565_Timer_Sum
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = N565_Timer_ComeBack
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = N565_Timer_Move
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    local addHp
    if(nil ~= N565_Temps) then
        for i, v in pairs(N565_Temps) do
            if(nil ~= v) then
                RemoveUnit(v)
                if(nil ~= N565_Unit and 0 < GetUnitState(v, UNIT_STATE_LIFE)) then
                    addHp = GetUnitState(N565_Unit, UNIT_STATE_LIFE) + GetUnitState(N565_Unit, UNIT_STATE_MAX_LIFE) * 0.01
                    if(addHp > GetUnitState(N565_Unit, UNIT_STATE_MAX_LIFE)) then
                        addHp = GetUnitState(N565_Unit, UNIT_STATE_MAX_LIFE)
                    end
                    SetUnitState(N565_Unit, UNIT_STATE_LIFE, addHp)
                end
            end
        end
    end
    N565_Temps = nil
    N565_Timer_Count = nil
    N565_Timer_Sum = nil
    N565_Create_Count = nil
    N565_Create_Max_Count = nil
    N565_Timer_ComeBack = nil
    N565_Timer_Move = nil
end

local function Create_Count(  )
    local timer = GetExpiredTimer()
    if(nil == N565_Unit) then
        skill_end()
        return
    end
    local point = GetUnitLoc(N565_Unit)
    local temp = CreateTempAndSetAbilityLv(Player(11), point, 0, 'Awan', 1, 20, 'mb01') 
    RemoveLocation(point)
    --SetUnitUserData(temp, 505)
    SetUnitState( temp, UNIT_STATE_MAX_LIFE, GetUnitState(N565_Unit, UNIT_STATE_MAX_LIFE) * 0.1)
    SetUnitState( temp, UNIT_STATE_LIFE, GetUnitState(temp, UNIT_STATE_MAX_LIFE))
    AddArrAny(N565_Temps, temp) 
    CreateDamageTrig(temp, -1)
    N565_Create_Count = N565_Create_Count + 1
    if(N565_Create_Count >= N565_Create_Max_Count) then
        DestroyTimer(timer)
        return
    end
end

local function Skill_Over_Handler( )
    skill_end()
end

local function Skill_Over( )
    local timer = GetExpiredTimer()
    if(nil == N565_Unit) then
        skill_end()
    end

    if(nil ~= N565_Temps) then
        for i, v in pairs(N565_Temps) do
            if(nil ~= v) then
                SetUnitMoveSpeed( v, 700 )
                IssuePointOrderLoc( v, "move", GetUnitLoc(N565_Unit) )
                UnitRemoveAbility( v, GetId('T057') )
            end
        end
    end

    local timer = CreateTimer()
    TimerStart(timer, 1, false, Skill_Over_Handler)
    N565_Timer_ComeBack = timer
end

local function Move_Count( )
    local timer = GetExpiredTimer()
    if(nil == N565_Unit or nil == N565_Temps) then
        skill_end()
    end

    for i, v in pairs(N565_Temps) do
        if(nil ~= v) then
            if(900 < GetDistance(v, N565_Unit)) then
                IssuePointOrderLoc( v, "move", GetUnitLoc(N565_Unit) )
            end
        end
    end
end

function N565_Action(skillUnit)
    N565_Unit = skillUnit
    local level = GetUnitAbilityLevel(N565_Unit, GetId('N564'))
    skill_end()
    N565_Temps = {}
    local max_count = GetCount(level)
    N565_Create_Max_Count = max_count
    N565_Create_Count = 0
    local timer = CreateTimer()
    TimerStart(timer, 0.1, true, Create_Count)
    N565_Timer_Count = timer
    timer = CreateTimer()
    TimerStart(timer, 16, false, Skill_Over)
    N565_Timer_Sum = timer
    timer = CreateTimer()
    TimerStart(timer, 1, true, Move_Count)
    N565_Timer_Move = timer
end