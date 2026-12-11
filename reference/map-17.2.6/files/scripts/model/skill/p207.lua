require "scripts.model.Item.i258"
local P207_Timer = {} 
local P207_CDTimer = {} 
--local P207_AddValue = {}
local function P207_Time_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, P207_Timer)
    local attacker  = Tower_ALL[index]
    --local value = P207_AddValue[index]
    DestroyTimer(timer)
    i258_P205_8_RemoveSkill(attacker,"P207")
   -- SetHeroInt(attacker,GetHeroInt(attacker, false) - value, true)
    P207_Timer[index] = nil
   -- P207_AddValue[index] = nil
end

local function P207_CDTime_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, P207_CDTimer)
    DestroyTimer(timer)
    P207_CDTimer[index] = nil
end

function P207_Action(attacker)
    local index = IsInTable(attacker, Tower_ALL)

    if(-1 == index) then
        return
    end

    local cdTime = P207_CDTimer[index]
    if(nil ~= cdTime) then
        return
    end

    local timer = P207_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
--[[     local skillLv = GetUnitAbilityLevel(attacker, GetId("P207"))
    
    local rate = 0
    if(skillLv == 10)
    then
        rate = 2
    elseif(skillLv == 9)
    then
        rate = 1.6
    elseif(skillLv == 8)
    then
        rate = 1.3
    elseif(skillLv == 7)
    then
        rate = 1.1
    elseif(skillLv == 6)
    then
        rate = 0.9
    elseif(skillLv == 5)
    then
        rate = 0.8
    elseif(skillLv == 4)
    then
        rate = 0.7
    elseif(skillLv == 3)
    then
        rate = 0.6
    elseif(skillLv == 2)
    then
        rate = 0.5
    elseif(skillLv == 1)
    then
        rate = 0.4
    end
    
    local heroInt = GetHeroInt(attacker, false)
    local addValue = math.floor((GetHeroInt(attacker, true) - heroInt ) * rate)
    SetHeroInt(attacker,heroInt + addValue, true) ]]
   -- DisplayTextToForce(GetPlayersAll(), heroInt)
    timer = CreateTimer()
    cdTime = CreateTimer()
    TimerStart(timer, 3, false, P207_Time_Over)
    TimerStart(cdTime, 6, false, P207_CDTime_Over)
    P207_Timer[index] = timer
    P207_CDTimer[index] = cdTime
   -- P207_AddValue[index] = addValue
   i258_P205_8_AddSkill(attacker,"P207")
end