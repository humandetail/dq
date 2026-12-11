require "scripts.model.Item.i258"
local P208_Timer = {} 
local P208_CDTimer = {} 
--local P208_AddStr = {}
--local P208_AddAgi = {}
--local P208_AddInt = {}
local function P208_Time_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, P208_Timer)
    local attacker  = Tower_ALL[index]
    --local addStr = P208_AddStr[index]
    --local addAgi = P208_AddAgi[index]
    --local addInt = P208_AddInt[index]
    DestroyTimer(timer)
    i258_P205_8_RemoveSkill(attacker,"P208")
    --SetHeroStr(attacker,GetHeroStr(attacker, false) - addStr, true)
    --SetHeroAgi(attacker,GetHeroAgi(attacker, false) - addAgi, true)
    --SetHeroInt(attacker,GetHeroInt(attacker, false) - addInt, true)
    P208_Timer[index] = nil
    --P208_AddStr[index] = nil
    --P208_AddAgi[index] = nil
    --P208_AddInt[index] = nil
end

local function P208_CDTime_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, P208_CDTimer)
    DestroyTimer(timer)
    P208_CDTimer[index] = nil
end

function P208_Action(attacker)
    local index = IsInTable(attacker, Tower_ALL)

    if(-1 == index) then
        return
    end

    local cdTime = P208_CDTimer[index]
    if(nil ~= cdTime) then
        return
    end
    
    local timer = P208_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    --[[ local skillLv = GetUnitAbilityLevel(attacker, GetId("P208"))
    
    local rate = 0
    if(skillLv == 10)
    then
        rate = 1.5
    elseif(skillLv == 9)
    then
        rate = 1.2
    elseif(skillLv == 8)
    then
        rate = 1
    elseif(skillLv == 7)
    then
        rate = 0.85
    elseif(skillLv == 6)
    then
        rate = 0.7
    elseif(skillLv == 5)
    then
        rate = 0.6
    elseif(skillLv == 4)
    then
        rate = 0.5
    elseif(skillLv == 3)
    then
        rate = 0.4
    elseif(skillLv == 2)
    then
        rate = 0.3
    elseif(skillLv == 1)
    then
        rate = 0.2
    end
    local heroStr = GetHeroStr(attacker, false)
    local heroAgi = GetHeroAgi(attacker, false)
    local heroInt = GetHeroInt(attacker, false)
    local addStr = math.floor((GetHeroStr(attacker, true) - heroStr ) * rate)
    local addAgi = math.floor((GetHeroAgi(attacker, true) - heroAgi ) * rate)
    local addInt = math.floor((GetHeroInt(attacker, true) - heroInt ) * rate)
    SetHeroStr(attacker,heroStr + addStr, true)
    SetHeroAgi(attacker,heroAgi + addAgi, true)
    SetHeroInt(attacker,heroInt + addInt, true) ]]
   -- DisplayTextToForce(GetPlayersAll(), heroInt)
    timer = CreateTimer()
    cdTime = CreateTimer()
    TimerStart(timer, 3, false, P208_Time_Over)
    TimerStart(cdTime, 6, false, P208_CDTime_Over)
    P208_Timer[index] = timer
    P208_CDTimer[index] = cdTime
--[[     P208_AddStr[index] = addStr
    P208_AddAgi[index] = addAgi
    P208_AddInt[index] = addInt ]]
    i258_P205_8_AddSkill(attacker,"P208")
end