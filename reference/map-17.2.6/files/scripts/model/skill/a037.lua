
local A037_Units = {}
local A037_Timer = {}
local A037_Timer_Rate = {}


local function Clear_End(index)
    local timer = A037_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = A037_Timer_Rate[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    A037_Units[index] = nil
    A037_Timer[index] = nil
    A037_Timer_Rate[index] = nil
end

local function Skill_End()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A037_Timer)
    DestroyTimer(timer)
    Clear_End(index)
end

local function timer_rate()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A037_Timer_Rate)
    local unit = A037_Units[index]
    if(nil == unit) then
        Clear_End(index)
        return
    end
    local HeroStr = GetHeroStr(unit, true)
    local HeroAgi = GetHeroAgi(unit, true)
    local HeroInt = GetHeroInt(unit, true)
    local damage = (HeroStr + HeroAgi + HeroInt) * 1
    SetRealDamagePoint( unit,0,500,GetUnitX(unit),GetUnitY(unit),damage )
    UnitRemoveBuffs( unit, false, true )
end

local function Skill_Start()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A037_Timer)
    local unit = A037_Units[index]
    DestroyTimer(timer)
    if(nil == unit) then
        Clear_End(index)
        return
    end
    timer = CreateTimer()
    TimerStart(timer, 1.2, false, Skill_End)
    A037_Timer[index] = timer
    timer = CreateTimer()
    TimerStart(timer, 0.1, true, timer_rate)
    A037_Timer_Rate[index] = timer

    CreateEffByUnit("superdarkflash.mdx", unit, "origin", 1.5, 1)
end

function A037_Action(skillUnit)
    local timer = CreateTimer()
    TimerStart(timer, 0.5, false, Skill_Start)
    local index = AddArrAny(A037_Timer, timer)
    A037_Units[index] = skillUnit
end