local japi = require 'jass.japi'
local A189_Eff = {}
local A189_skillTarLoc = {}
--local A189_Timer = {} 
local A189_ReleaseTimer = {} 

function A189_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    local angle = AngleBetweenPoints(point,skillTarLoc)
    local loc_x = GetUnitX(unit) + 200 * Cos(math.rad(angle))
    local loc_y = GetUnitY(unit) + 200 * Sin(math.rad(angle))
    local point2 = Location(loc_x,loc_y)

    local eff
    if(GetUnitTypeId(unit) == GetId('G116')) then
        eff = CreateEffAtLoc("Hero_KeeperOfTheLight_N1S_T_Ball.mdx", point2, 3,1)
    else
        eff = CreateEffAtLoc("Abilities\\Weapons\\FarseerMissile\\FarseerMissile.mdl", point2, 3,1)
    end
    
   -- local timer = A189_Timer[index]
    local releaseTimer = A189_ReleaseTimer[index]
--[[     if(nil ~= timer) then
        DestroyTimer(timer)
    end ]]
    if(nil ~= releaseTimer) then
        DestroyTimer(releaseTimer)
    end

    local skillLv = GetUnitAbilityLevel(unit, GetId('A189'))
    local readyTime = skillLv
    if(skillLv > 2) then
        readyTime = 2
    end

    --timer = CreateTimer()
    releaseTimer = CreateTimer()
    --TimerStart(timer, 4, false, A189_Time_Over)
    TimerStart(releaseTimer,readyTime, false, A189_ReleaseTimer_Over)
    --A189_Timer[index] = timer
    A189_ReleaseTimer[index] = releaseTimer
    A189_Eff[index] = eff
    A189_skillTarLoc[index] = skillTarLoc
end

function A189_Release(unit)
    local index = GetUnitUserData(unit)
    local point =  GetUnitLoc(unit)
    local position = A189_skillTarLoc[index]
    local eff = A189_Eff[index] 
    --计算出蓄力出的技能等级
    local skillLv = GetUnitAbilityLevel(unit, GetId('A189'))
    local onceDamage = 0
    if(1 == skillLv) then
        onceDamage = 1500
    elseif(2 == skillLv) then
        onceDamage = 2000
    elseif(3 == skillLv) then
        onceDamage = 3750
    elseif(4 == skillLv) then
        onceDamage = 4500
    elseif(5 == skillLv) then
        onceDamage = 5250
    elseif(6 == skillLv) then
        onceDamage = 6000
    end
    if(nil == A189_ReleaseTimer[index]) then
        return
    end
    local lv_T207 = R2I(R2I(TimerGetElapsed(A189_ReleaseTimer[index])) * onceDamage / 1000)
    if(Has_A_Item(unit))then
        lv_T207 = R2I(lv_T207 * 1.9)
    end

    local tempname = 'T207'
    if(GetUnitTypeId(unit) == GetId('G116')) then
        tempname = 'T566'
    end
    
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempname, lv_T207, 1,"q064")
    SetUnitScale(temp,1.5,1.5,1.5 )
    SetUnitUserData(temp, index)
    IssuePointOrderLoc( temp, "carrionswarm", position )
    DestroyEffect(eff)
    A189_Eff[index] = nil
    A189_skillTarLoc[index] = nil
end

function A189_ReleaseTimer_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A189_ReleaseTimer)
    local unit = Tower_ALL[index]
    IssueImmediateOrder( unit, "stop" )
    DestroyTimer(timer)
    A189_ReleaseTimer[index] = nil
end

--[[ function A189_Time_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A189_Timer)
    DestroyTimer(timer)
    A189_Timer[index] = nil
end ]]