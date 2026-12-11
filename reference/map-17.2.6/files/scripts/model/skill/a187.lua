local japi = require "jass.japi"
local A187_timer = {}
local A187_Defunit ={}
A187_tarDefunit = {}

local function A187_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A187_timer)
    local defUnit = A187_Defunit[index]
    DestroyTimer(timer)
    if(nil ~= defUnit) then
        UnitRemoveAbility( defUnit, GetId("T198"))
    end
    A187_timer[index] = nil
    A187_Defunit[index] = nil
end

function A187_Action(unit,defUnit)
    --DisplayTextToForce(GetPlayersAll(), GetArrRealLen(defUnitArr))
    A187_tarDefunit[GetUnitUserData(unit)] = defUnit
    local index = IsInTable(defUnit, A187_Defunit)
    if(index == -1) then
        index = AddArrAny(A187_Defunit,defUnit)
    end
    local skillLv = GetUnitAbilityLevel(unit, GetId('A187'))
    local timer = A187_timer[index]
    if(GetUnitAbilityLevel(defUnit, GetId('T198')) > skillLv ) then
        return
    else
        DestroyTimer(timer)
    end 
    timer = CreateTimer()
    TimerStart(timer, 7, false, A187_Over)
    A187_timer[index] = timer
    UnitRemoveAbility( defUnit, GetId("T198"))
    UnitAddAbility(defUnit,GetId("T198"))
    UnitMakeAbilityPermanent( defUnit, true, GetId("T198") )
    SetUnitAbilityLevel(defUnit, GetId("T198"),skillLv)
end

function A187_Sp_Damage()
    local attacker = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    local unit
    local effLoc
    local moneyFlag
    local damage = japi.GetEventDamage(0)
    local range = 520
    local level = GetUnitAbilityLevel(attacker, GetId('T198'))
    local flag = 0.4 + level * 0.1
    local effName = "Abilities\\Spells\\Other\\Cleave\\CleaveDamageTarget.mdl"
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, range, null)
    effLoc = GetUnitLoc(defUnit)
    local angle = AngleBetweenPoints(GetUnitLoc(attacker),GetUnitLoc(defUnit))
    local eff = CreateEffAtLoc(effName, effLoc, 1,2)
    japi.EXEffectMatRotateZ(eff,angle)
    japi.EXSetEffectSpeed(eff,0.5)
    for _ in _loop_() do
        unit = FirstOfGroup(unitG) 
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and unit ~= defUnit and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            moneyFlag = 1
            if(GetUnitTypeId(unit) == GetId('m999') or GetUnitTypeId(unit) == GetId('m998')) then
                moneyFlag = 0.2
            end
            SetRealDamage(attacker, unit, damage * flag * moneyFlag)
            effLoc = GetUnitLoc(unit)
            CreateEffAtLoc(effName, effLoc, 0.5)
            RemoveLocation(effLoc)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end