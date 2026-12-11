local japi = require "jass.japi"

local A384_Timer = {}

local A384_Temp = {}
local A384_Damage_Arr = {}

local function A384_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A384_Timer)
    local unit = Tower_ALL[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    if nil ~= unit then
        UnitRemoveAbility(unit, GetId("T360"))
    end
    A384_Timer[index] = nil
end

function A384_Action(unit)
    local index = GetUnitUserData(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A384'))
    local timer = A384_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    UnitAddAbility( unit, GetId('T360') )
    SetUnitAbilityLevel(unit, GetId('T360'), 1)
    timer = CreateTimer()
    TimerStart(timer, 5 + level, false, A384_Over)
    A384_Timer[index] = timer
    CreateEffByUnit("T2391.MDX",unit, "hand right", 5 + level, 1)
end

function A384_Attack(Hero, defUnit, attacker)
    local index = GetUnitUserData(Hero)
    local damage = japi.GetEventDamage(0)
    local level = GetUnitAbilityLevel(unit, GetId('A384'))
    local point = GetUnitLoc(defUnit)
    local angle = AngleBetweenPoints(point, GetUnitLoc(attacker))
    local skillLoc = SomeSkillChooseLoc(point, point, angle)
    local distance = 200 + 100 * level
    local temp = A384_Temp[index]
    if nil == temp or GetUnitState(temp, UNIT_STATE_LIFE) <= 0 then
        temp = CreateTempAndSetAbilityLv(GetOwningPlayer(Hero), skillLoc, 0, "T358", 1, 5 ,"q197")
        A384_Temp[index] = temp
    else
        SetUnitPositionLoc(temp, skillLoc)
    end
    A384_Damage_Arr[index] = damage * 0.5
    japi.EXSetAbilityDataReal(japi.EXGetUnitAbility(temp, GetId("T358")), 1, 110, distance)
    SetUnitUserData(temp, index)
    IssuePointOrderLoc( temp, "carrionswarm", point)
end

function A384_Damage(unit, defUnit)
    japi.EXSetEventDamage(0)
    local index = GetUnitUserData(unit)
    local damage = A384_Damage_Arr[index]
    if GetUnitAbilityLevel(unit, GetId('T360')) > 0 then
        local loc_x = GetUnitX(defUnit)
        local loc_y = GetUnitY(defUnit)
       -- SetRealDamagePoint(unit, 0, 300, loc_x, loc_y, damage)
       SetPhyDamagePoint(unit, 0, 200, loc_x, loc_y, damage)
    else
        --SetRealDamage(unit, defUnit, damage)
        SetPhyDamage(unit, defUnit, damage)
    end
end

function A384_Dead(unit)
    local index = GetUnitUserData(unit)
    A384_Temp[index] = nil
    A384_Damage_Arr[index] = nil
end
