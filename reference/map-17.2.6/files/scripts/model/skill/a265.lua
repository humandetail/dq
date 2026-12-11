A265_Timers = {}
local A265_Number = {}
local A265_skillID = {}

local function A265_End(timer)
    local index = IsInTable(timer, A265_Timers)
    DestroyTimer(timer)
    A265_Timers[index] = nil
    A265_Number[index] = nil
end

local function A265_Damage(unit, skillID)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local level = GetUnitAbilityLevel(unit, skillID)
    local maxMANA = GetUnitState(unit, UNIT_STATE_MAX_MANA)
    --每秒造成 等级*150 和 最高魔法值10%的 法术伤害
    local damage = level * 150 + maxMANA * 0.1
    --DisplayTextToForce(GetPlayersAll(), "紫苑爆发"..damage)
    SetMagicDamagePoint( unit,0,400,loc_x,loc_y,damage )
end

local function A265_time_Loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A265_Timers)
    local unit = Tower_ALL[index]
    local skillID = A265_skillID[index]
    A265_Damage(unit, skillID)
    A265_Number[index] = A265_Number[index] + 1
    if A265_Number[index] >= 10 then
        A265_End(timer)
    end
end

function A265_Action(unit, skillID)
    local index = GetUnitUserData(unit)
    local timer = A265_Timers[index]
    if(nil ~= timer) then
        A265_End(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 1, true, A265_time_Loop)
    A265_Timers[index] = timer
    A265_Number[index] = 1
    A265_skillID[index] = skillID
    A265_Damage(unit, skillID)
end