local japi = require "jass.japi"
local A260_nowNumber = {}
local A260_Timers = {}
local A260_skillID = {}

local function A260_Damage(unit, skillID)
    local index = GetUnitUserData(unit)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local unitG = CreateGroup()
    local level = GetUnitAbilityLevel(unit, skillID)
    local defUnit
    local damage = GetUnitState(unit, UNIT_STATE_MAX_LIFE) * (0.7 + level * 0.1)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defUnit, Player(11))) then
            if(GetUnitTypeId(unit) == GetId('G089')) then
                CreateEffByUnit("T2100.mdx", defUnit, "origin", 1,1)
            else
                CreateEffByUnit("Doodads\\Cinematic\\FireTrapUp\\FireTrapUp.mdl", defUnit, "origin", 1,1)
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)  
    SetRealDamagePoint( unit,0,800,loc_x,loc_y,damage )
end

local function A260_Skill_Loop_End(unit,time)
    local index = IsInTable(time, A260_Timers)
    DestroyTimer(time)
    A260_Timers[index] = nil
    A260_nowNumber[index] = nil
    japi.EXSetUnitMoveType( unit, 0x01 )
    local point = GetUnitLoc(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A242'))
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T425', level, 1)
    IssueImmediateOrder( temp, "stomp") 
    if(GetUnitTypeId(unit) == GetId('G089')) then
        CreateEffByUnit("T2019.mdx", unit, "origin", 1,1)
    else
        CreateEffByUnit("firenova2.mdx", unit, "origin", 1,1)
    end
    SetUnitState( unit, UNIT_STATE_LIFE, GetUnitState(unit, UNIT_STATE_MAX_LIFE))
    SetUnitState( unit, UNIT_STATE_MANA, GetUnitState(unit, UNIT_STATE_MAX_MANA))
    japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('A258')), 1, 0)
    japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('A259')), 1, 0)
end

local function A260_Skill_Loop()
    local time = GetExpiredTimer()
    local index = IsInTable(time, A260_Timers)
    local unit = Tower_ALL[index]
    local skillID = A260_skillID[index]
    japi.EXSetUnitMoveType( unit, 0x01 )
    A260_Damage(unit, skillID)
    A260_nowNumber[index] = A260_nowNumber[index] + 1
    if (4 <= A260_nowNumber[index]) then 
        A260_Skill_Loop_End(unit,time)
    end
end

function A260_Action(unit, skillID)
    japi.EXSetUnitMoveType( unit, 0x01 )
    local index = GetUnitUserData(unit)
    local time = A260_Timers[index]
    if(nil ~= time) then
        A260_Skill_Loop_End(unit,time)
    end
    time = CreateTimer()
    A260_Damage(unit, skillID)
    TimerStart(time, 1.01, true, A260_Skill_Loop)
    A260_Timers[index] = time
    A260_nowNumber[index] = 0
    A260_skillID[index] = skillID
    if(nil ~= A259_judge[index])then
        A259_Skill_Clear(unit,index)
    end
end