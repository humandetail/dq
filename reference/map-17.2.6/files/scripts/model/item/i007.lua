local i007_Timers = {}

local function i007_time_loop() 
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i007_Timers)
    local unit = Tower_ALL[index]
    local attribute = Get_UnitData_By_ID(GetUnitTypeId(unit), "Primary")
    local num = 0
    if "STR" == attribute then
        num = GetHeroStr(unit, true)
    elseif "AGI" == attribute then
        num = GetHeroAgi(unit, true)
    elseif "INT" == attribute then
        num = GetHeroInt(unit, true)
    end

    local damage = math.floor(3 * num)
    SetPhyDamagePoint(unit, 0, 400, GetUnitX(unit), GetUnitY(unit), damage)
    if TxShow then
        CreateEffAtLoc("i007_1.mdx", GetUnitLoc(unit), 0.5, 1)
    end
end

function i007_Action(unit)
    local index = GetUnitUserData(unit)
    local timer = i007_Timers[index]
    if(timer ~= nil) then
        return
    end
    timer = CreateTimer()
    i007_Timers[index] = timer
    TimerStart(timer, 3, true, i007_time_loop)
end

function i007_Close(unit)
    local index = GetUnitUserData(unit)
    local timer = i007_Timers[index]
    if(timer ~= nil) then
        DestroyTimer(timer)
        i007_Timers[index] = nil
    end
end
