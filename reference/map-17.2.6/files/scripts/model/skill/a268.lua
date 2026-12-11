local A268_timer = {}
local A268_temp = {}
local A268_number = {}
local A268_direction = {}

local A268_timertemp = {}
local A268_temp1 = {}
local A268_temp2 = {}
local A268_temp3 = {}
local A268_temp4 = {}
local A268_temp5 = {}
local A268_temp6 = {}
local A268_temp7 = {}

local function A268_disappear()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A268_timertemp)
    RemoveDestructable( A268_temp1[index] )
    RemoveDestructable( A268_temp2[index] )
    RemoveDestructable( A268_temp3[index] )
    RemoveDestructable( A268_temp4[index] )
    RemoveDestructable( A268_temp5[index] )
    RemoveDestructable( A268_temp6[index] )
    RemoveDestructable( A268_temp7[index] )
    A268_timertemp[index] = nil
    A268_temp1[index] = nil
    A268_temp2[index] = nil
    A268_temp3[index] = nil
    A268_temp4[index] = nil
    A268_temp5[index] = nil
    A268_temp6[index] = nil
    A268_temp7[index] = nil
end

local function A268_end(index)
    local timer = A268_timer[index]
    local temp = A268_temp[index]
    local loc = GetUnitLoc(temp)
    local angle = A268_direction[index]
    local unit = Tower_ALL[index]

    local tempname = "O001"
    local modelscale = 0.7
    if(GetUnitTypeId(unit) == GetId('G094')) then
        tempname = "O002"
        modelscale = 0.9
    end
    --七座冰山
    local temp1 = CreateDestructable(GetId(tempname), GetLocationX(PolarProjectionBJ(loc, 250, angle)), GetLocationY(PolarProjectionBJ(loc, 250, angle)), 0, modelscale, 0)
    local temp2 = CreateDestructable(GetId(tempname), GetLocationX(PolarProjectionBJ(loc, 250, angle - 30)), GetLocationY(PolarProjectionBJ(loc, 250, angle - 30)), 0, modelscale, 0)
    local temp3 = CreateDestructable(GetId(tempname), GetLocationX(PolarProjectionBJ(loc, 250, angle + 30)), GetLocationY(PolarProjectionBJ(loc, 250, angle + 30)), 0, modelscale, 0)
    local temp4 = CreateDestructable(GetId(tempname), GetLocationX(PolarProjectionBJ(loc, 250, angle - 60)), GetLocationY(PolarProjectionBJ(loc, 250, angle - 60)), 0, modelscale, 0)
    local temp5 = CreateDestructable(GetId(tempname), GetLocationX(PolarProjectionBJ(loc, 250, angle + 60)), GetLocationY(PolarProjectionBJ(loc, 250, angle + 60)), 0, modelscale, 0)
    local temp6 = CreateDestructable(GetId(tempname), GetLocationX(PolarProjectionBJ(loc, 250, angle - 90)), GetLocationY(PolarProjectionBJ(loc, 250, angle - 90)), 0, modelscale, 0)
    local temp7 = CreateDestructable(GetId(tempname), GetLocationX(PolarProjectionBJ(loc, 250, angle + 90)), GetLocationY(PolarProjectionBJ(loc, 250, angle + 90)), 0, modelscale, 0)
    --给个清兵的范围伤害，也为了不让怪卡住
    local temp8 = CreateUnitAtLoc( GetOwningPlayer(unit), GetId("q075"), loc, angle)
    SetUnitUserData(temp8, index)
    local level = GetUnitAbilityLevel(unit, GetId('A268'))
    UnitAddAbility( temp8, GetId("N"..(level+164)) )
    UnitApplyTimedLife(temp8, GetId("BHwe"), 6)

    local timertemp = CreateTimer()
    TimerStart(timertemp, 5, false, A268_disappear)
    A268_timertemp[index] = timertemp
    A268_temp1[index] = temp1
    A268_temp2[index] = temp2
    A268_temp3[index] = temp3
    A268_temp4[index] = temp4
    A268_temp5[index] = temp5
    A268_temp6[index] = temp6
    A268_temp7[index] = temp7

    if(nil ~= timer)then
        DestroyTimer(timer)
    end
    if(nil ~= temp)then
        RemoveUnit(temp)
    end
    A268_timer[index] = nil
    A268_temp[index] = nil
    A268_number[index] = nil
    A268_direction[index] = nil
end

local function A268_launch(index)
    local unit = Tower_ALL[index]
    local angle = A268_direction[index]
    local temp = A268_temp[index]
    SetUnitX(temp,GetUnitX(temp) + 100 * Cos(math.rad(angle)))
    SetUnitY(temp,GetUnitY(temp) + 100 * Sin(math.rad(angle)))
end

local function A268_damage()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A268_timer)
    A268_number[index] = A268_number[index] + 1
    if(A268_number[index] > 15) then
        A268_end(index)
        return
    end
    local unit = Tower_ALL[index]
    local temp = A268_temp[index]

    local level = GetUnitAbilityLevel(unit, GetId('A268'))
    local HeroStr = GetHeroStr(unit, false)
    local damage = level * HeroStr

    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, GetUnitX(temp), GetUnitY(temp), 200, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            SetPhyDamage( unit, defUnit, damage )
            A268_end(index)
            GroupClear(unitG)
            DestroyGroup(unitG)
            return
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    A268_launch(index)
end

function A268_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    local angle = AngleBetweenPoints(point,skillTarLoc)
    local temp = CreateUnit( GetOwningPlayer(unit), GetId("q074"), GetUnitX(unit), GetUnitY(unit), angle)
    local timer = CreateTimer()
    TimerStart(timer, 0.05, true, A268_damage)
    A268_temp[index] = temp
    A268_number[index] = 0
    A268_direction[index] = angle
    A268_timer[index] = timer
end