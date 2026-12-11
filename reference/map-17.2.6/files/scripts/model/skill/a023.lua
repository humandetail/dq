A023_SUM = {}
A023_TIMERS = {}
A023_COUNT = {}
function A023_Action()
    local attacker = GetAttacker()
    local level = GetUnitAbilityLevel(attacker, GetId('A023'))
    local index = IsInTable(attacker, Tower_ALL)
    local addAtk = 0
    local A023_MaxCount = 300
    if(Has_A_Item(attacker)) then
        A023_MaxCount = 600
    end
    if(1 == level)
    then
        addAtk = 5
    elseif(2 == level)
    then
        addAtk = 6
    elseif(3 == level)
    then
        addAtk = 7
    elseif(4 == level)
    then
        addAtk = 8
    elseif(5 == level)
    then
        addAtk = 9
    elseif(6 == level)
    then
        addAtk = 10
    end
    local timer = nil
    if(nil ~= A023_TIMERS[index])
    then
        timer = A023_TIMERS[index]
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    if(nil == A023_SUM[index])
    then
        A023_SUM[index] = 0
    end
    if(nil == A023_COUNT[index]) then
        A023_COUNT[index] = 0
    end
    if(A023_MaxCount < A023_COUNT[index]) then
        addAtk = 0
    else
        A023_COUNT[index] = A023_COUNT[index] + 1
        SetUnitState(attacker, ConvertUnitState(0x13), GetUnitState(attacker, ConvertUnitState(0x13)) + addAtk)
    end
    TimerStart(timer, 15, false, A023_time_end)
    A023_SUM[index] = A023_SUM[index] + addAtk
    A023_TIMERS[index] = timer
end

function A023_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A023_TIMERS)
    local attacker = Tower_ALL[index]
    if(nil ~= attacker) then
        SetUnitState(attacker, ConvertUnitState(0x13), GetUnitState(attacker, ConvertUnitState(0x13)) - A023_SUM[index])
    end
    DestroyTimer(timer)
    A023_SUM[index] = nil
    A023_TIMERS[index] = nil
    A023_COUNT[index] = nil
    --japi.EXSetAbilityDataString(japi.EXGetUnitAbility(attacker, GetId('A023')), 1, 215, "吃屎吧")
end