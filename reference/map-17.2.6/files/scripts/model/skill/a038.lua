local A038_Timer = {}
local A038_Count = {}

local function A038_time_end()
    local timer = GetExpiredTimer()
    local timerArr = nil
    local heroIndex = 0
    local timerIndex = 0
    DestroyTimer(timer)

    for i,v in pairs(A038_Timer) do
        timerArr = A038_Timer[i]
        timerIndex = IsInTable(timer, timerArr)
        if(-1 ~= timerIndex) then
            heroIndex = i
            break
        end
    end
    if(0 == heroIndex) then
        return
    end
    local attacker = Tower_ALL[heroIndex]
    local count = A038_Count[heroIndex][timerIndex]
    if(nil ~= attacker) then
        local HeroStr = GetHeroStr(attacker, false)
        local HeroAgi = GetHeroAgi(attacker, false)
        local HeroInt = GetHeroInt(attacker, false)
        SetHeroStr( attacker, HeroStr - count, false )
        SetHeroAgi( attacker, HeroAgi - count, false )
        SetHeroInt( attacker, HeroInt - count, false )
--[[         SetUnitState( attacker, UNIT_STATE_LIFE, GetUnitState(attacker, UNIT_STATE_MAX_LIFE))
        SetUnitState( attacker, UNIT_STATE_MANA, GetUnitState(attacker, UNIT_STATE_MAX_MANA)) ]]
    end
    A038_Count[heroIndex][timerIndex] = nil
    A038_Timer[heroIndex][timerIndex] = nil
end

function A038_Action(attacker)
    local HeroStr = GetHeroStr(attacker, false)
    local HeroAgi = GetHeroAgi(attacker, false)
    local HeroInt = GetHeroInt(attacker, false)
    local index = GetUnitUserData(attacker)
    local level = GetUnitAbilityLevel(attacker, GetId('A038'))
    local time = 0
    local addCount = 0
    if(1 == level) then
        time = 20
        addCount = 3
    elseif (2 == level) then
        time = 22
        addCount = 4
    elseif (3 == level) then
        time = 24
        addCount = 5
    elseif (4 == level) then
        time = 26
        addCount = 6
    elseif (5 == level) then
        time = 28
        addCount = 7
    elseif (6 == level) then
        time = 30
        addCount = 8
    end
    if(0 == time) then
        return
    end
    SetHeroStr( attacker, HeroStr + addCount, false )
    SetHeroAgi( attacker, HeroAgi + addCount, false )
    SetHeroInt( attacker, HeroInt + addCount, false )
--[[     SetUnitState( attacker, UNIT_STATE_LIFE, GetUnitState(attacker, UNIT_STATE_MAX_LIFE))
    SetUnitState( attacker, UNIT_STATE_MANA, GetUnitState(attacker, UNIT_STATE_MAX_MANA)) ]]
    local timer = CreateTimer()
    TimerStart(timer, time, false, A038_time_end)
    local timerArr = A038_Timer[index]
    local coutArr = A038_Count[index]
    if(nil == timerArr) then
        timerArr = {}
    end
    if(nil == coutArr) then
        coutArr = {}
    end
    AddArrAny(timerArr, timer)
    AddArrAny(coutArr, addCount)
    A038_Timer[index] = timerArr
    A038_Count[index] = coutArr
end