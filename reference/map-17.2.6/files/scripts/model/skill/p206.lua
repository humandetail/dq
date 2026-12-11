require "scripts.model.Item.i258"
local P206_Timer = {} 
local P206_CDTimer = {} 
--local P206_AddValue = {}
local function P206_Time_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, P206_Timer)
    local attacker  = Tower_ALL[index]
    --local value = P206_AddValue[index]
    DestroyTimer(timer)
    i258_P205_8_RemoveSkill(attacker,"P206")
 --SetHeroAgi(attacker,GetHeroAgi(attacker, false) - value, true)
    P206_Timer[index] = nil
 --   P206_AddValue[index] = nil
end

local function P206_CDTime_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, P206_CDTimer)
    DestroyTimer(timer)
    P206_CDTimer[index] = nil
end

function P206_Action(attacker)
    local index = IsInTable(attacker, Tower_ALL)

    if(-1 == index) then
        return
    end

    local cdTime = P206_CDTimer[index]
    if(nil ~= cdTime) then
        return
    end

    local timer = P206_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
--[[     local skillLv = GetUnitAbilityLevel(attacker, GetId("P206"))
    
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
    
    local heroAgi = GetHeroAgi(attacker, false)
    local addValue = math.floor((GetHeroAgi(attacker, true) - heroAgi ) * rate)
    SetHeroAgi(attacker,heroAgi + addValue, true) ]]
   -- DisplayTextToForce(GetPlayersAll(), heroAgi)
    timer = CreateTimer()
    cdTime = CreateTimer()
    TimerStart(timer, 3, false, P206_Time_Over)
    TimerStart(cdTime, 6, false, P206_CDTime_Over)
    P206_Timer[index] = timer
    P206_CDTimer[index] = cdTime
   -- P206_AddValue[index] = addValue
   i258_P205_8_AddSkill(attacker,"P206")
end