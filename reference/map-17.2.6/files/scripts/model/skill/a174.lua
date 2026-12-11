local A174_temp = {}
local A174_timer = {}
local A174_point = {}
local A174_Count = {}
local A174_AbilityId = {}
local eff_Q = "q040"

local function A174_End(index)
    local timer = A174_timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    A174_temp[index] = nil
    A174_timer[index] = nil
    A174_Count[index] = nil
    A174_point[index] = nil
    A174_AbilityId[index] = nil
end

local function A174_Add()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A174_timer)
    local unit = Tower_ALL[index]
    local temp = A174_temp[index]
    local point = A174_point[index]
    if(nil == temp) then return end
    if(1 > A174_Count[index]) then
        A174_End(index)
    end
    local skillLv = GetUnitAbilityLevel(temp, GetId(A174_AbilityId[index]))
    if(4 <= skillLv) then
        skillLv = 4
    end
    SetUnitAbilityLevel(temp,GetId(A174_AbilityId[index]), skillLv + 1)
    local eff_temp =  CreateUnitAtLoc(GetOwningPlayer(unit), GetId(eff_Q), point, 0)
    UnitApplyTimedLife(eff_temp, GetId("BHwe"), 1)
    A174_Count[index] = A174_Count[index] - 1
    -- DisplayTextToForce(GetPlayersAll(), "lv  " .. skillLv)
end

function A174_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    if(nil ~= A174_timer[index]) then
        A174_End(index)
    end
    local timer = CreateTimer()
    local point = skillTarLoc
    local AbilityId = nil
    local Lv = GetUnitAbilityLevel(unit, GetId('A174'))
    if(1 == Lv) then
        AbilityId = 'T190'
    elseif (2 == Lv) then
        AbilityId = 'T191'
    elseif (3 == Lv) then
        AbilityId = 'T192'
    elseif (4 == Lv) then
        AbilityId = 'T193'
    elseif (5 == Lv) then
        AbilityId = 'T194'
    elseif (6 <= Lv) then
        AbilityId = 'T195'
    end
    if(GetUnitTypeId(unit) == GetId('G070')) then 
        eff_Q = "q044"
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, AbilityId, 1,5 )
    local eff_temp =  CreateUnitAtLoc(GetOwningPlayer(unit), GetId(eff_Q), point, 0)
    UnitApplyTimedLife(eff_temp, GetId("BHwe"), 1)
    TimerStart(timer, 1, true, A174_Add)
    A174_Count[index] = 5
    A174_temp[index] = temp
    A174_point[index] = point
    A174_timer[index] = timer
    A174_AbilityId[index] = AbilityId
end
--技能被中断
function A174_Dur_End()
    local unit = GetTriggerUnit()
    local index = GetUnitUserData(unit)
    A174_End(index)
end
