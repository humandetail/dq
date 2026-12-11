A126_Timer = {} 
A126_Unit_BB = {} 
local A126_DurTime = 7

function A126_Action(unit)
    local index = IsInTable(unit, Tower_ALL)
    local timer = A126_Timer[index]
    if(nil ~= timer) then
        A126_End_Times(index)
    end
    local skillLv = GetUnitAbilityLevel(unit, GetId('A126'))
    --如果有小熊那么将小熊加攻击
    local unit_BB = DeLuYi_XiongLingHuoBan[index]
    if (nil ~= unit_BB) then
        UnitRemoveAbility(unit_BB, GetId("T145"))
        UnitAddAbility(unit_BB,GetId("T145"))
        UnitMakeAbilityPermanent( unit_BB, true, GetId("T145") )
        SetUnitAbilityLevel(unit_BB, GetId("T145"),skillLv)
        A126_Unit_BB[index] = unit_BB

        CreateEffByUnit("Abilities\\Spells\\NightElf\\BattleRoar\\RoarTarget.mdl", unit_BB, "overhead", A126_DurTime)
    end
    UnitRemoveAbility(unit, GetId("T145"))
    UnitAddAbility(unit,GetId("T145"))
    UnitMakeAbilityPermanent( unit, true, GetId("T145") )
    SetUnitAbilityLevel(unit, GetId("T145"),skillLv)
    timer = CreateTimer()
    TimerStart(timer, A126_DurTime, false, A126_time_end) 
    A126_Timer[index] = timer
end

function A126_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A126_Timer)
    A126_End_Times(index)
end

function A126_End_Times(index)
    local unit = Tower_ALL[index]
    local unit_BB = A126_Unit_BB[index]
    local timer = A126_Timer[index]
    UnitRemoveAbility(unit, GetId("T145"))
    if (nil ~= unit_BB) then
        UnitRemoveAbility(unit_BB, GetId("T145"))
    end
    DestroyTimer(timer)
    A126_Unit_BB[index] = nil
    A126_Timer[index] = nil
end


