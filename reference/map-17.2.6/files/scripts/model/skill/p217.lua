require "scripts.model.Item.i258"
local P217_Timer = {} 
local P217_CDTimer = {} 
--local P217_AddValue = {}
local function P217_Time_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, P217_Timer)
    local attacker  = Tower_ALL[index]
    --local value = P217_AddValue[index]
    DestroyTimer(timer)
    i258_P205_8_RemoveSkill(attacker,"P217")
    --SetHeroInt(attacker,GetHeroInt(attacker, false) - value, true)
    P217_Timer[index] = nil
    --P217_AddValue[index] = nil
end

local function P217_CDTime_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, P217_CDTimer)
    DestroyTimer(timer)
    P217_CDTimer[index] = nil
end

function P217_Action(attacker)
    local index = IsInTable(attacker, Tower_ALL)

    if(-1 == index) then
        return
    end

    local cdTime = P217_CDTimer[index]
    if(nil ~= cdTime) then
        return
    end

    local timer = P217_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
--[[     local skillLv = GetUnitAbilityLevel(attacker, GetId("P217"))
    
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
    TimerStart(timer, 6, false, P217_Time_Over)
    TimerStart(cdTime, 9, false, P217_CDTime_Over)
    P217_Timer[index] = timer
    P217_CDTimer[index] = cdTime
   -- P217_AddValue[index] = addValue
   i258_P205_8_AddSkill(attacker,"P217")
end