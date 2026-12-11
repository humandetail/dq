local japi = require "jass.japi"
A083_Timer = {}
A083_Count = {}

function A083_ADD_Int(attacker,defUnit)
    local HeroInt = GetHeroInt(attacker, false)
    local index = IsInTable(attacker, Tower_ALL)
    local level = GetUnitAbilityLevel(attacker, GetId('A083'))
    local time = 70
    local addCount = 0
    if(1 == level) then
        addCount = 3
    elseif (2 == level) then
        addCount = 4
    elseif (3 == level) then
        addCount = 5
    elseif (4 == level) then
        addCount = 6
    elseif (5 == level) then
        addCount = 7
    elseif (6 == level) then
        addCount = 8
    end
    if(0 == addCount) then
        return
    end
    SetHeroInt( attacker, HeroInt + addCount, true )
    local timer = CreateTimer()
    TimerStart(timer, time, false, A083_time_end)
    local timerArr = A083_Timer[index]
    local coutArr = A083_Count[index]
    if(nil == timerArr) then
        timerArr = {}
    end
    if(nil == coutArr) then
        coutArr = {}
    end
    AddArrAny(timerArr, timer)
    AddArrAny(coutArr, addCount)
    A083_Timer[index] = timerArr
    A083_Count[index] = coutArr
    return addCount
end
function A083_Action(attacker,defUnit ) 
    --DisplayTextToForce(GetPlayersAll(), "智力增加")
    --UnitRemoveBuffs( defUnit, false, true )
    --local damage = japi.GetEventDamage(0)
    --[[ if (0 < GetUnitAbilityLevel(defUnit, GetId('Bpsd'))) then
        DisplayTextToForce(GetPlayersAll(), "没有清除")
    end ]]
    local addCount = A083_ADD_Int(attacker,defUnit)
    --1级 7%  满级12%
    local damage = GetUnitState( attacker,UNIT_STATE_MANA )*(addCount*0.01 + 0.06)

    if(Has_A_Item(attacker)) then
        local loc_x = GetUnitX(defUnit)
        local loc_y = GetUnitY(defUnit)
        SetMagicDamagePoint( attacker,0,285,loc_x,loc_y,damage )
    else
        SetMagicDamage(attacker, defUnit, damage)
    end
    
end

function A083_time_end()
    local timer = GetExpiredTimer()
    local timerArr = nil
    local heroIndex = 0
    local timerIndex = 0
    for i,v in pairs(A083_Timer) do
        timerArr = A083_Timer[i]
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
    local count = A083_Count[heroIndex][timerIndex]
    if(nil ~= attacker) then
        local HeroInt = GetHeroInt(attacker, false)
        SetHeroInt( attacker, HeroInt - count, true )
    end
    DestroyTimer(timer)
    A083_Count[heroIndex][timerIndex] = nil
    A083_Timer[heroIndex][timerIndex] = nil
end