local A077_Number = {}
local A077_Timer = {}
local A077_Temp = {}
local A077_Temp2 = {}
local A077_TempTimer = {}

local function A077_Number_End(index)
    local timer = A077_TempTimer[index]
    DestroyTimer(timer)
    local temp = A077_Temp[index]
    if(nil ~= temp) then
        SetUnitAnimationByIndex( temp,10)
    end
    temp = A077_Temp2[index]
    if(nil ~= temp) then
        SetUnitAnimationByIndex( temp,10)
    end
    --就俩数字 不用清除了
--[[     A077_Temp[index] = nil
    A077_Temp2[index] = nil ]]
    A077_TempTimer[index] = nil
end

local function A077_Number_Hide()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A077_TempTimer)
    A077_Number_End(index)
end

function A077_Action(unit)
    local index = IsInTable(unit, Tower_ALL)
    local duration = 4   --buff持续时间
    local number = 60   --buff计数爆发次数
    if(nil == A077_Number[index]) then
        A077_Number[index] = 0
    -- 如果下次攻击次数是60次 那么触发如意棒法
    elseif(A077_Number[index] >= (number - 1)) then
        A077_Number_End(index)
        A077_Number[index] = 0
        local timer = A077_Timer[index]
        timer = CreateTimer()
        TimerStart(timer, duration, false, A077_Timer_Over)
        A077_Timer[index] = timer
        --给大圣技能
        local skillLv = GetUnitAbilityLevel(unit, GetId('A077'))
        UnitAddAbility(unit,GetId('A078'))
        SetUnitAbilityLevel(unit, GetId('A078'), skillLv)
        CreateEffByUnit("AZ_RYBF_BUFF.MDX", unit, "overhead", duration)
        if nil ~= A079_Majia_Arr[index] then
            for i,v in pairs(A079_Majia_Arr[index]) do
                UnitAddAbility(v,GetId('A078'))
                SetUnitAbilityLevel(v, GetId('A078'), skillLv)
                CreateEffByUnit("AZ_RYBF_BUFF.MDX", v, "overhead", duration)
            end
        end
        
       -- DisplayTextToForce(GetPlayersAll(), "如意棒法开启")
    else
        A077_Number[index] = A077_Number[index] + 1
        local tensNum = math.modf(A077_Number[index]/10)
        local singleNum = math.fmod(A077_Number[index],10)
        local temp = A077_Temp[index]
        local unitLoc = GetUnitLoc(unit)
        if(nil == temp) then
            temp = CreateUnitAtLoc(GetOwningPlayer(unit), GetId('q048'), unitLoc, 0)
        end
        SetUnitAnimationByIndex( temp,singleNum)
        SetUnitPositionLoc(temp, unitLoc)
        A077_Temp[index] = temp

        temp = A077_Temp2[index]
        if(nil == temp) then
            temp = CreateUnitAtLoc(GetOwningPlayer(unit), GetId('q049'), unitLoc, 0)
        end
        SetUnitAnimationByIndex( temp,tensNum)
        SetUnitPositionLoc(temp, unitLoc)
        A077_Temp2[index] = temp

        local tempTimer = A077_TempTimer[index]
        if(nil ~= tempTimer) then
            DestroyTimer(tempTimer)
        end
        tempTimer = CreateTimer()
        TimerStart(tempTimer,1.5, false, A077_Number_Hide)
        A077_TempTimer[index] = tempTimer
    end
end

function A077_Timer_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A077_Timer)
    local unit = Tower_ALL[index]
    UnitRemoveAbility( unit, GetId('A078'))
    DestroyTimer(timer)
    if nil ~= A079_Majia_Arr[index] then
        for i,v in pairs(A079_Majia_Arr[index]) do
            UnitRemoveAbility( v, GetId('A078'))
        end
    end
    A077_Timer[index] = nil
    A077_Number[index] = nil
   -- DisplayTextToForce(GetPlayersAll(), "如意棒法结束")
end

function A077_time_end(unit)
    local index = GetUnitUserData(unit)
    local temp1 = A077_Temp[index]
    local temp2 = A077_Temp2[index]
    UnitApplyTimedLife(temp1, GetId("BHwe"), 0.1)
    UnitApplyTimedLife(temp2, GetId("BHwe"), 0.1)
    A077_Temp[index] = nil
    A077_Temp2[index] = nil
end