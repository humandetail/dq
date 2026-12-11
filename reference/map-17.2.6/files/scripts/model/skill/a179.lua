local A179_Timers = {}
local A179_TarNumber = {}

local function A179_time_end(index)
    local unit = Tower_ALL[index]
    local timer = A179_Timers[index]
    DestroyTimer(timer)
    A179_Timers[index] = nil
    A179_TarNumber[index] = nil
end

local function A179_time_loop() 
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A179_Timers)
    local unit = Tower_ALL[index]
    local skillLv = GetUnitAbilityLevel(unit, GetId('A179'))
    local damage = skillLv * 300
    SetMagicDamagePoint( unit,0,800,GetUnitX(unit),GetUnitY(unit),damage )
    A179_TarNumber[index] = A179_TarNumber[index] - 1
    if(A179_TarNumber[index] <= 0) then
        A179_time_end(index)
    end
end

function A179_Action(unit)
    local index = IsInTable(unit, Tower_ALL)
    local timer = A179_Timers[index]
    if(timer ~= nil) then
        A179_time_end(index)
    end
    timer = CreateTimer()
    local skillLv = GetUnitAbilityLevel(unit, GetId('A179'))
    A179_Timers[index] = timer
    A179_TarNumber[index] = 14
    TimerStart(timer, 1, true, A179_time_loop)
    local damage = skillLv * 400 + 200
    SetMagicDamagePoint( unit,0,800,GetUnitX(unit),GetUnitY(unit),damage )
    if (true == TxShow and GetUnitTypeId(unit) == GetId('G065')) then
        CreateEffByUnit("AZ_heroEmber_E.mdx", unit, "origin", 14)
    else
        CreateEffByUnit("Abilities\\Spells\\Other\\ImmolationRed\\ImmolationRedTarget.mdl", unit, "chest", 14)
    end
    
end
