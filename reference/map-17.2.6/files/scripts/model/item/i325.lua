local japi = require 'jass.japi'
local i325_Eff = {}
local i325_Point = {}
--i325_Timer = {} 
i325_ReleaseTimer = {} 
function i325_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    --local HeroInt = GetHeroInt(unit, true)
    local eff
    if(true == TxShow) then
        eff = CreateEffAtLoc("AZ_BW_Lina_T1.MDX", skillTarLoc, 4,1)
        japi.EXSetEffectSpeed(eff,0.26)
    end
   -- local timer = i325_Timer[index]
    local releaseTimer = i325_ReleaseTimer[index]
--[[     if(nil ~= timer) then
        DestroyTimer(timer)
    end ]]
    if(nil ~= releaseTimer) then
        DestroyTimer(releaseTimer)
    end
    timer = CreateTimer()
    releaseTimer = CreateTimer()
    --TimerStart(timer, 5, false, i325_Time_Over)
    TimerStart(releaseTimer, i325_Target[GetConvertedPlayerId(GetOwningPlayer(unit))], false, i325_ReleaseTimer_Over)
    --i325_Timer[index] = timer
    i325_ReleaseTimer[index] = releaseTimer
    i325_Eff[index] = eff
    i325_Point[index] = skillTarLoc
end

function i325_Release(unit)
    local index = GetUnitUserData(unit)
    --DisplayTextToForce(GetPlayersAll(), "刷新了"..math.floor(TimerGetElapsed(i325_Timer[index])))
 --[[    local eff = i325_Eff[index]
    DestroyEffect(eff) ]]
    --DisplayTextToForce(GetPlayersAll(), "刷新了"..math.floor(TimerGetElapsed(i325_Timer[index])))
    if(true == TxShow) then
        CreateEffAtLoc("AZ_BW_Lina_T2.MDX", i325_Point[index], 4,2)
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), i325_Point[index], 0, 'T078',math.floor(TimerGetElapsed(i325_ReleaseTimer[index])), 1,"q001" )
    SetUnitUserData(temp, index)
    IssueImmediateOrder( temp,"stomp")
    local eff = i325_Eff[index]
    if(nil ~= eff) then
        DestroyEffect(eff)
    end
    i325_Eff[index] = nil
    i325_Point[index] = nil
    --刀圈冬季本 寒冬雪落
    Mall_ActivityTask_Update_Winter(GetOwningPlayer(unit),9,1)
    --local HeroInt = GetHeroInt(unit, true)
end

function i325_ReleaseTimer_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i325_ReleaseTimer)
    local unit = Tower_ALL[index]
    IssueImmediateOrder( unit, "stop" )
    --DisplayTextToForce(GetPlayersAll(), "刷新了")
    DestroyTimer(timer)
    i325_ReleaseTimer[index] = nil
end
