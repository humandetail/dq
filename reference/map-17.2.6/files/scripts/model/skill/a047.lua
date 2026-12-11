A047_Timers = {}
function A047_Study( skillUnit, skillType)
    local index = IsInTable(skillUnit, Tower_ALL)
    local timer = A047_Timers[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.5, true, A047_time_round)
    A047_Timers[index] = timer
end

function A047_time_round()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A047_Timers)
    local skillUnit = Tower_ALL[index]
    if(nil == skillUnit) then
        DestroyTimer(timer)
        A047_Timers[index] = nil
    end
    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)

    local level = GetUnitAbilityLevel(skillUnit, GetId('A047'))
    local HeroInt = GetHeroInt(skillUnit, true)
    local damage = 0
    if(1 == level) then
        damage = 160
    elseif (2 == level) then
        damage = 200 + 0.2 * HeroInt
    elseif (3 == level) then
        damage = 240 + 0.4 * HeroInt
    elseif (4 == level) then
        damage = 280 + 0.6 * HeroInt
    elseif (5 == level) then
        damage = 320 + 0.8 * HeroInt
    elseif (6 == level) then
        damage = 400 + 1.0 * HeroInt
    end
    if(0 == damage) then
        return
    end
    SetMagicDamagePoint( skillUnit,0,1000,loc_x,loc_y,damage / 2 )
end