local A156_DefUnit = {}
local A156_Timers = {}
function A156_Action(unit,defUnit)
    local index = IsInTable(defUnit, A156_DefUnit)
    local timer = A156_Timers[index]
    if(timer ~= nil) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    local skillLv = GetUnitAbilityLevel(unit, GetId('A156'))
    local time = 3 + skillLv*0.5
    A156_Timers[index] = timer
    A156_DefUnit[index] = defUnit

    TimerStart(timer, time, false, A156_time_end)
    CreateEffByUnit("Abilities\\Spells\\Other\\TalkToMe\\TalkToMe.mdl", defUnit, "overhead", time)
    CreateEffByUnit("fatesedict.mdx", defUnit, "origin", time)

    UnitAddAbility(defUnit,GetId("T167"))
    UnitMakeAbilityPermanent( defUnit, true, GetId("T167") )
end

function A156_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A156_Timers)
    local defUnit = A156_DefUnit[index]
    UnitRemoveAbility( defUnit, GetId("T167"))
    DestroyTimer(timer)
    A156_Timers[index] = nil
    A156_DefUnit[index] = nil
end
