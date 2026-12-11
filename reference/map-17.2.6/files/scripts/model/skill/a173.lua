local japi = require "jass.japi"
local A173_DefUnit = {}
local A173_Light = {}
local A173_Eff_Timers = {}
local A173_Buff_Timers = {}
local A173_damage_Num = {}
local A173_Temp = {}

local function A173_Light_Clear(index)
    if(nil == A173_Light[index]) then
        return
    end
    for i,v in pairs(A173_Light[index]) do
        if(nil ~= v) then
            DestroyLightning(v)
        end
    end
    A173_Light[index] = nil
end

local function A173_Eff_over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A173_Eff_Timers)
    DestroyTimer(timer)
    A173_Light_Clear(index)
    A173_Eff_Timers[index] = nil

end

local function A173_Unit_Clear(index)
    if(nil == A173_DefUnit[index]) then
        return
    end
    for i,v in pairs(A173_DefUnit[index]) do
        if(nil ~= v) then
            UnitRemoveAbility(v, GetId("T188"))
        end
    end
    A173_DefUnit[index] = nil
end


local function A173_Debuff_over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A173_Buff_Timers)
    DestroyTimer(timer)
    A173_Unit_Clear(index)
    A173_damage_Num[index] = nil
    A173_Buff_Timers[index] = nil
end

local function Add_Unit_To_A173_DefUnit(DefUnitARR, unit)
    AddArrAny(DefUnitARR, unit)
    CreateEffByUnit("Abilities\\Spells\\Undead\\Curse\\CurseTarget.mdl", unit, "head",6 ,4)
    UnitAddAbility(unit, GetId("T188"))
end

function A173_Action(unit,defUnit)
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local tempUnit
    local Num = 0
    local Lv_num
    local damage_Num = 0.30
    local Rng
    local Lv = GetUnitAbilityLevel(unit, GetId('A173'))
    if(1 == Lv) then
        Lv_num = 3
        Rng = 300
    elseif (2 == Lv) then
        Lv_num = 4
        Rng = 350
    elseif (3 == Lv) then
        Lv_num = 5
        Rng = 400
    elseif (4 == Lv) then
        Lv_num = 6
        Rng = 450
    elseif (5 == Lv) then
        Lv_num = 7
        Rng = 500
    elseif (6 == Lv) then
        Lv_num = 8
        Rng = 550
    else
        return
    end
    local unitG = CreateGroup()
    local timer = CreateTimer()
    TimerStart(timer, 6, false, A173_Debuff_over)
    local index = AddArrAny(A173_Buff_Timers, timer)
    A173_damage_Num[index] = damage_Num
    local DefUnitARR = {}
    Add_Unit_To_A173_DefUnit(DefUnitARR, defUnit)
    Num = Num + 1
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, Rng, null)
    for _ in _loop_() do
        tempUnit = FirstOfGroup(unitG)
        if(tempUnit == nil or Lv_num <= Num) then
            break
        end
        if(IsUnitOwnedByPlayer(tempUnit, Player(11)) and 0 < GetUnitState(tempUnit, UNIT_STATE_LIFE) and defUnit ~= tempUnit) then
            Add_Unit_To_A173_DefUnit(DefUnitARR,tempUnit)
            Num = Num + 1
        end
        GroupRemoveUnit(unitG, tempUnit)
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    A173_Unit_Clear(index)
    A173_DefUnit[index] = DefUnitARR
    timer = CreateTimer()
    TimerStart(timer, 0.5, false, A173_Eff_over)
    index = AddArrAny(A173_Eff_Timers, timer)
    --创建闪电链
    local lighting = nil
    local LightArr = {AddLightningEx("SPLK", true, GetUnitX(unit), GetUnitY(unit), 100, GetUnitX(defUnit), GetUnitY(defUnit), 100)}
    for i,v in pairs(DefUnitARR) do
        if(nil ~= v and nil ~= DefUnitARR[i+1]) then
            lighting = AddLightningEx("SPLK", true, GetUnitX(v), GetUnitY(v), 100, GetUnitX(DefUnitARR[i+1]), GetUnitY(DefUnitARR[i+1]), 100)
            AddArrAny(LightArr,lighting)
        end 
    end
    A173_Light_Clear(index)
    A173_Light[index] = LightArr

    index = GetPlayerId(GetOwningPlayer(unit)) + 1
    local temp = CreateUnitAtLoc(GetOwningPlayer(unit), GetId("q039"), GetUnitLoc(unit), 0)
    UnitApplyTimedLife(temp, GetId("BHwe"), 7)
    SetUnitUserData(temp, GetUnitUserData(unit))
    A173_Temp[index] = temp
end


function A173_Damage(realAtker,defUnit)
    local damage = japi.GetEventDamage(0)
    local index = GetUnitUserData(realAtker)
    local A173_index = {}
    local damage_Num
    local temp = A173_Temp[GetPlayerId(GetOwningPlayer(realAtker)) + 1]
    if(nil == temp or 0 >= GetUnitState( temp, UNIT_STATE_LIFE)) then
        return
    end
    SetUnitUserData(temp, index)
    for i,v in pairs(A173_DefUnit) do
        index = IsInTable(defUnit, v)
        if(index ~= -1) then
            AddArrAny(A173_index, i)
        end
    end
    for j,k in pairs(A173_index) do
        damage_Num = A173_damage_Num[k]
        if(nil == damage_Num) then
            damage_Num = 0
        end
        damage = damage * damage_Num    
        -- DisplayTextToForce(GetPlayersAll(), "damage   "..damage)
        if(nil ~= A173_DefUnit[k]) then
            for i,v in pairs(A173_DefUnit[k]) do
                if(nil ~= v and v ~= defUnit ) then
                    if(isMagicDamage(japi.EXGetEventDamageData(4))) then
                        SetMagicDamage( temp, v, damage )
                    elseif(isPhyDamage(japi.EXGetEventDamageData(4))) then
                        SetPhyDamage( temp, v, damage )
                    elseif(isRealDamage(japi.EXGetEventDamageData(4))) then
                        SetRealDamage( temp, v, damage )
                    end 
                end
            end
        end
    end
    A173_index = nil
end