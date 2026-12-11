

local A249_timer = {}
local A249_total_frequency = {}
local A249_Now_frequency = {}
local A249_Own = {}
local A249_direction = {}
local A249_vest = {}
local A249_position = {}
local A249_lightning = {}

local A249_number = {}
local A249_AAA = {}

local A249_mon = {}

local oneFlyDis = 50

--启动耗蓝
local function A249_Cost_Mana(unit)
    local ConNumCost = 40
    local PerNumCost = 0.05
    --满足这个条件就是飞不起来
    if GetUnitState(unit, UNIT_STATE_MANA) < GetUnitState(unit, UNIT_STATE_MAX_MANA) * PerNumCost + ConNumCost then
        return false
    else
        SetUnitState( unit, UNIT_STATE_MANA, GetUnitState(unit, UNIT_STATE_MANA) - (GetUnitState(unit, UNIT_STATE_MAX_MANA) * PerNumCost + ConNumCost) )
        return true
    end
end

--飞行期间耗蓝
local function A249_CostFly_Mana(unit)
    local ConNumCost = 13
    local PerNumCost = 0.005
    --满足这个条件就是飞不动了
    if GetUnitState(unit, UNIT_STATE_MANA) < GetUnitState(unit, UNIT_STATE_MAX_MANA) * PerNumCost + ConNumCost then
        return false
    else
        SetUnitState( unit, UNIT_STATE_MANA, GetUnitState(unit, UNIT_STATE_MANA) - (GetUnitState(unit, UNIT_STATE_MAX_MANA) * PerNumCost + ConNumCost) )
        return true
    end
end

local function A249_Stop_It(index)
    local unit = A249_Own[index]
    local timer = A249_timer[index]
    local temp = A249_vest[index]
    local lightning = A249_lightning[index]
    SetUnitVertexColor(unit, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(100))
    SetUnitAnimation( unit, "spell" )
    if(nil ~= timer)then
        DestroyTimer(timer)
    end
    if(nil ~= temp)then
        RemoveUnit(temp)
    end
    DestroyLightning( lightning )
    A249_total_frequency[index] = nil
    A249_Now_frequency[index] = nil
    A249_direction[index] = nil
    A249_Own[index] = nil
    A249_timer[index] = nil
    A249_vest[index] = nil
    A249_position[index] = nil
    A249_lightning[index] = nil

    A249_number[index] = nil
    A249_AAA[index] = nil

    A249_mon[index] = nil
end

local function A249_start_up(index)
    local unit = A249_Own[index]
    local angle = A249_direction[index]
    local temp = A249_vest[index]
    local point = A249_position[index]
    local lightning = A249_lightning[index]
    SetUnitX(unit,GetUnitX(unit) + oneFlyDis * Cos(math.rad(angle)))
    SetUnitY(unit,GetUnitY(unit) + oneFlyDis * Sin(math.rad(angle)))
    SetUnitX(temp,GetUnitX(unit) + oneFlyDis * Cos(math.rad(angle)))
    SetUnitY(temp,GetUnitY(unit) + oneFlyDis * Sin(math.rad(angle)))
    MoveLightningLoc( lightning, point, GetUnitLoc(unit) )
end

local function A247_Set_Out()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A249_timer)
    local unit = A249_Own[index]
    A249_Now_frequency[index] = A249_Now_frequency[index] + 1
    if(A249_Now_frequency[index] > A249_total_frequency[index] or false == A249_CostFly_Mana(unit)) then
        A249_Stop_It(index)
        return
    end
    local defUnit
    local level = GetUnitAbilityLevel(unit, GetId('A249'))
    local HeroInt = GetHeroInt(unit, true)
    local damage = 0

    if(1 == level)then
        damage = (HeroInt + 50)*A249_Now_frequency[index]*2 + 150
    elseif(2 == level)then
        damage = (HeroInt + 100)*A249_Now_frequency[index]*2 + 300 
    elseif(3 == level)then
        damage = (HeroInt + 150)*A249_Now_frequency[index]*2 + 450
    elseif(4 == level)then
        damage = (HeroInt + 200)*A249_Now_frequency[index]*2 + 600
    elseif(5 == level)then
        damage = (HeroInt + 250)*A249_Now_frequency[index]*2 + 750
    elseif(6 == level)then
        damage = (HeroInt + 300)*A249_Now_frequency[index]*2 + 900
    end
    damage = math.floor(damage)
   -- DisplayTextToForce(GetPlayersAll(), A249_Now_frequency[index])
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, GetUnitX(unit), GetUnitY(unit), 200, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE) and IsInTable(defUnit, A249_mon[index]) == -1) then
            SetMagicDamage( unit, defUnit, damage )
            AddArrAny(A249_mon[index], defUnit)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    if(nil == A249_number[index])then
        A249_number[index] = 0
    end
    A249_number[index] = A249_number[index] + 1
    if(true == TxShow and 3 == A249_number[index]) then
        if(GetUnitTypeId(unit) == GetId('G088')) then
            CreateEffAtLoc("Hero_STormSpirit_N2S_E_Target.mdx", GetUnitLoc(unit), 1, 2)
        else
            CreateEffAtLoc("lightning_ball_tail_fx.mdx", GetUnitLoc(unit), 0.1, 2)
        end
        A249_number[index] = nil
    end
    if(Has_A_Item(unit))then
        if(nil == A249_AAA[index])then
            A249_AAA[index] = 0
        end
        A249_AAA[index] = A249_AAA[index] + 1
        if(10 == A249_AAA[index]) then
            A247_Action(unit)
            A249_AAA[index] = nil
        end
    end
    A249_start_up(index)
end

function A249_Action(unit,skillTarLoc)
    if false == A249_Cost_Mana(unit) then
        DisplayTimedTextToPlayer(GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00您的法力值不足。|r" )
        UnitRemoveAbility( unit, GetId('T424'))
        UnitRemoveAbility( unit, GetId('T416'))
        return
    end
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    local spacing = DistanceBetweenPoints(point,skillTarLoc)
    local angle = AngleBetweenPoints(point,skillTarLoc)
    local number = 0
    local divisor = math.modf(spacing/100) * 2
    local level = GetUnitAbilityLevel(unit, GetId('A249'))
    local time = 0.5 / (2 * level + 13)
    SetUnitVertexColor(unit, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(0))
    local timer = A249_timer[index]
    if(nil ~= timer)then
        A249_Stop_It(index)
    end
    local tempname = "q071"
    if(GetUnitTypeId(unit) == GetId('G088')) then
        tempname = "q072"
    end
    local temp = CreateUnit( GetOwningPlayer(unit), GetId(tempname), GetUnitX(unit), GetUnitY(unit), angle)
    if(GetUnitTypeId(unit) == GetId('G088')) then
        local lightning = AddLightningLoc( "", point, GetUnitLoc(unit) )
    else
        local lightning = AddLightningLoc( "FORK", point, GetUnitLoc(unit) )
    end
    A249_mon[index] = {}
    timer = CreateTimer()
    TimerStart(timer, time, true, A247_Set_Out)
    A249_total_frequency[index] = divisor
    A249_Now_frequency[index] = number
    A249_direction[index] = angle
    A249_Own[index] = unit
    A249_timer[index] = timer
    A249_vest[index] = temp
    A249_position[index] = point
    A249_lightning[index] = lightning
end