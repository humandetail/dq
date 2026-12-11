A298_tarDefunit = {}
local A298_timer = {}
local A298_Defunit ={}

local function A298_end(index)
    local timer = A298_timer[index]
    if(nil ~= timer)then
        DestroyTimer(timer)
    end
    local defUnit = A298_Defunit[index]
    UnitRemoveAbility( defUnit, GetId("T481"))
    UnitRemoveAbility( defUnit, GetId("T482"))
    A298_timer[index] = nil
    A298_Defunit[index] = nil
end
 
local function A298_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A298_timer)
    A298_end(index)
end

function A298_Action(unit,defUnit)
    local index = GetUnitUserData(unit)
    A298_tarDefunit[index] = defUnit
    local skinType
    local iceLv
    local thunderLv
    local fireLv
    skinType,iceLv,thunderLv,fireLv = GetBallLvToUnit(unit)

    local durTime = 9

    local timer = A298_timer[index]
    if(nil ~= timer)then 
        A298_end(index)
    end

    timer = CreateTimer()
    TimerStart(timer, durTime, false, A298_Over)
    A298_timer[index] = timer
    A298_Defunit[index] = defUnit

    if 1 == skinType then
        CreateEffByUnit("Hero_Invoker_N3S_Z_Target1.mdx", defUnit, "origin", 1)
        CreateEffByUnit("Hero_Invoker_N3S_Z_Target2.mdx", defUnit, "overhead", durTime)
    else
        CreateEffByUnit("Abilities\\Spells\\Items\\AIsp\\SpeedTarget.mdl", defUnit, "overhead",durTime)
    end
    UnitAddAbility(defUnit,GetId("T481"))
    UnitMakeAbilityPermanent( defUnit, true, GetId("T481") )
    SetUnitAbilityLevel(defUnit, GetId("T481"),thunderLv)
    UnitAddAbility(defUnit,GetId("T482"))
    UnitMakeAbilityPermanent( defUnit, true, GetId("T482") )
    SetUnitAbilityLevel(defUnit, GetId("T482"),fireLv) 
end

