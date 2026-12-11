require "scripts.model.Item.i258"
local P205_Timer = {} 
local P205_CDTimer = {} 
--local P205_AddValue = {}

local function P205_Time_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, P205_Timer)
    local attacker  = Tower_ALL[index]
    --local value = P205_AddValue[index]
    DestroyTimer(timer)
    i258_P205_8_RemoveSkill(attacker,"P205")
    --SetHeroStr(attacker,GetHeroStr(attacker, false) - value, true)
    P205_Timer[index] = nil
    --P205_AddValue[index] = nil
end

local function P205_CDTime_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, P205_CDTimer)
    DestroyTimer(timer)
    P205_CDTimer[index] = nil
end

function P205_Action(attacker)
    local index = IsInTable(attacker, Tower_ALL)

    if(-1 == index) then
        return
    end

    local cdTime = P205_CDTimer[index]
    if(nil ~= cdTime) then
        return
    end

    local timer = P205_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
--[[     local skillLv = GetUnitAbilityLevel(attacker, GetId("P205"))
    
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
    
    local heroStr = GetHeroStr(attacker, false)
    local addValue = math.floor((GetHeroStr(attacker, true) - heroStr ) * rate)
    SetHeroStr(attacker,heroStr + addValue, true) ]]
   -- DisplayTextToForce(GetPlayersAll(), heroStr)
    timer = CreateTimer()
    cdTime = CreateTimer()
    TimerStart(timer, 3, false, P205_Time_Over)
    TimerStart(cdTime, 6, false, P205_CDTime_Over)
    P205_Timer[index] = timer
    P205_CDTimer[index] = cdTime
    --P205_AddValue[index] = addValue
    i258_P205_8_AddSkill(attacker,"P205")
end