local japi = require 'jass.japi'
local A204_Timer_Arr = {}
local A204_Unit_Arr = {}
local A204_DefUnit_Arr = {}
local A204_Damage_Arr= {}
local A204_Number = {}

local A204_Rate = {}

--来回的总次数
local Max_Number = 45
--每个环的增量
local oneRng = 50
--每个环的交集
local constantRng = 20

local function A204_end(index)
    local timer = A204_Timer_Arr[index]
    DestroyTimer(timer)
    A204_Timer_Arr[index] = nil
    A204_DefUnit_Arr[index] = nil
    A204_Unit_Arr[index] = nil
    A204_Damage_Arr[index] = nil
    A204_Number[index] = nil
    A204_Rate[index] = nil
end

local function damage_start()
   -- DisplayTextToForce(GetPlayersAll(), "BB")
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A204_Timer_Arr)
    local unit = A204_Unit_Arr[index]
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local unitG = CreateGroup()
    local number
    A204_Number[index] = A204_Number[index] + 1
    --大于45的时候告辞
    if Max_Number < A204_Number[index] then
        if 1 == A204_Rate[index] then
            A204_Number[index] = 0
            A204_Rate[index] = A204_Rate[index] - 1
            A204_DefUnit_Arr[index] = {}
            if(GetUnitTypeId(unit) == GetId('G104')) then
                CreateEffByUnit("AZ_diangun02_F_fx.mdx", unit, "origin", 3,1.09)
            else
                CreateEffByUnit("AZ_diangun01_F_fx2.mdx", unit, "origin", 3,1.09)
            end
        else
            A204_end(index)
        end
        return
    --大于23的时候用 number =  总数 - 当前次数
    elseif math.ceil(Max_Number/2) <= A204_Number[index] then
        --等于23的时候 清空伤害数组
        if math.ceil(Max_Number/2) == A204_Number[index] then
            A204_DefUnit_Arr[index] = {}
        end
        number = Max_Number - A204_Number[index]
    --小于23的时候number = 当前次数
    else
        number = A204_Number[index]
    end
--[[     DisplayTextToForce(GetPlayersAll(), "number"..number)
    DisplayTextToForce(GetPlayersAll(), "A204_Number[index]"..A204_Number[index]) ]]
    local rngMax = number * oneRng + constantRng
    local rngMin = (number - 1) * oneRng
    local defUnit
    local Distance
    local damage = A204_Damage_Arr[index] 
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, rngMax, null)
    for _ in _loop_() do
       -- DisplayTextToForce(GetPlayersAll(), "CC")
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit)then break end
        GroupRemoveUnit(unitG, defUnit)
        Distance = GetDistance(unit, defUnit )
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE) and rngMax >= Distance and rngMin <= Distance and -1 == IsInTable(defUnit,A204_DefUnit_Arr[index])) then             
            SetRealDamage( unit, defUnit,damage )
            --在无CD状态下
            if(IsKillCdSkill(unit)) then
                Item_Attack_Special(unit, defUnit)
            end
            AddArrAny(A204_DefUnit_Arr[index], defUnit)
        end 
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

function A204_Action(unit)
    --DisplayTextToForce(GetPlayersAll(), "AAAAAAAAAAA")
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    local Rng = 20
    local damage
    local Lv = GetUnitAbilityLevel(unit, GetId('A204'))
    local atk = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
    if(1 == Lv) then
        damage = atk * 1
    elseif (2 == Lv) then
        damage = atk * 1.4
    elseif (3 == Lv) then
        damage = atk * 1.8
    elseif (4 == Lv) then
        damage = atk * 2.2
    elseif (5 == Lv) then
        damage = atk * 2.6
    elseif (6 == Lv) then
        damage = atk * 3
    else
        return
    end
    if(Has_A_Item(unit)) then
        damage = atk * 5
    end
    local timer = CreateTimer()
    A204_Number[index] = 0
    A204_Unit_Arr[index] = unit
    A204_Damage_Arr[index] = damage
    A204_DefUnit_Arr[index] = {}
    A204_Timer_Arr[index] = timer
    A204_Rate[index] = 1
    TimerStart(timer, 0.05, true, damage_start)
--[[     local eff =  CreateEffAtLoc("AZ_diangun01_F_fx2.mdx", point, 3, 1.2)
    japi.EXSetEffectZ(eff,20) ]]
    if(GetUnitTypeId(unit) == GetId('G104')) then
        CreateEffByUnit("AZ_diangun02_F_fx.mdx", unit, "origin", 3,1.09)
    else
        CreateEffByUnit("AZ_diangun01_F_fx2.mdx", unit, "origin", 3,1.09)
    end
end
