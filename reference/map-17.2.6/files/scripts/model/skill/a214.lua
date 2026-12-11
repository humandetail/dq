--左手斧头
local A214_Axe_left = {} 
 --右手斧头
local A214_Axe_right = {}
--目标点
local Tar_point = {}
 --左手斧头中点
local Mid_point_Left = {}
--右手斧头中点
local Mid_point_Right = {} 
 --计时器
local A214_Timer_Arr = {}
 --敌人组
local A214_tarUnits = {}
 --次数
local A214_Number = {}
 --施法者
local A214_unit = {} 

local japi = require 'jass.japi'


local function A214_Clear(unit,Axe_Left,Axe_Right,index)
    local timer = A214_Timer_Arr[index]
    local level = GetUnitAbilityLevel(unit, GetId('A214'))
    if(Has_A_Item(unit)) then
        japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('A214')), 1, 0)
    end
    if nil ~= timer then
        DestroyTimer(timer)
    end
    A214_Number[index] = nil
    A214_Timer_Arr[index] = nil
    --两个斧头马甲
    A214_Axe_left[index] = nil
    A214_Axe_right[index] = nil
    --最终点
    Tar_point[index] = nil
    --两个中点
    Mid_point_Left[index] = nil
    Mid_point_Right[index] = nil
    --自己
    A214_unit[index] = nil
    --敌人组
    A214_tarUnits[index] = nil
    

    RemoveUnit(Axe_Left)
    RemoveUnit(Axe_Right)
end

local function A214_SetLoc(unit)
    local index = GetUnitUserData(unit)
    --设置伤害为技能等级
    local level = GetUnitAbilityLevel(unit, GetId('A214'))
    local damage = ( level + 3 ) * GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.1  + level * 200 + 300
    --两个斧头
    local Axe_Left = A214_Axe_left[index]
    local Axe_Right = A214_Axe_right[index]
    --最终点
    local tar_point = Tar_point[index]
    local tar_point_X = GetLocationX(tar_point)
    local tar_point_Y = GetLocationY(tar_point)
    --两个中点
    local A214_Mi_point_Left = Mid_point_Left[index]
    local A214_Mi_point_Left_X = GetLocationX(A214_Mi_point_Left)
    local A214_Mi_point_Left_Y = GetLocationY(A214_Mi_point_Left)

    local A214_Mi_point_Right = Mid_point_Right[index]
    local A214_Mi_point_Right_X = GetLocationX(A214_Mi_point_Right)
    local A214_Mi_point_Right_Y = GetLocationY(A214_Mi_point_Right)
    --自己
    local unit = A214_unit[index]
    local unit_x = GetUnitX(unit)
    local unit_y = GetUnitY(unit)
    local number = A214_Number[index]
    if(number <= 11)then
        SetUnitX(Axe_Left,unit_x + (A214_Mi_point_Left_X - unit_x) / 12 * number)
        SetUnitY(Axe_Left,unit_y + (A214_Mi_point_Left_Y - unit_y) / 12 * number)
        SetUnitX(Axe_Right,unit_x + (A214_Mi_point_Right_X - unit_x) / 12 * number)
        SetUnitY(Axe_Right,unit_y + (A214_Mi_point_Right_Y - unit_y) / 12 * number)
    elseif(number > 11 and number <= 32)then
        SetUnitX(Axe_Left,A214_Mi_point_Left_X + (tar_point_X - A214_Mi_point_Left_X) / 22 * (number - 11))
        SetUnitY(Axe_Left,A214_Mi_point_Left_Y + (tar_point_Y - A214_Mi_point_Left_Y) / 22 * (number - 11))
        SetUnitX(Axe_Right,A214_Mi_point_Right_X + (tar_point_X - A214_Mi_point_Right_X) / 22 * (number - 11))
        SetUnitY(Axe_Right,A214_Mi_point_Right_Y + (tar_point_Y - A214_Mi_point_Right_Y) / 22 * (number - 11))
    elseif(number > 32 and number <= 53)then
        SetUnitX(Axe_Right,tar_point_X + (A214_Mi_point_Left_X - tar_point_X) / 22 * (number - 32))
        SetUnitY(Axe_Right,tar_point_Y + (A214_Mi_point_Left_Y - tar_point_Y) / 22 * (number - 32))
        SetUnitX(Axe_Left,tar_point_X + (A214_Mi_point_Right_X - tar_point_X) / 22 * (number - 32))
        SetUnitY(Axe_Left,tar_point_Y + (A214_Mi_point_Right_Y - tar_point_Y) / 22 * (number - 32))
    elseif(number > 53)then
        SetUnitX(Axe_Right,A214_Mi_point_Left_X + (unit_x - A214_Mi_point_Left_X) / 12 * (number - 53))
        SetUnitY(Axe_Right,A214_Mi_point_Left_Y + (unit_y - A214_Mi_point_Left_Y) / 12 * (number - 53))
        SetUnitX(Axe_Left,A214_Mi_point_Right_X + (unit_x - A214_Mi_point_Right_X) / 12 * (number - 53))
        SetUnitY(Axe_Left,A214_Mi_point_Right_Y + (unit_y - A214_Mi_point_Right_Y) / 12 * (number - 53))
    end

    local Axe_Left_X = GetUnitX(Axe_Left)
    local Axe_Left_Y = GetUnitY(Axe_Left)
    local Axe_Right_X = GetUnitX(Axe_Right)
    local Axe_Right_Y = GetUnitY(Axe_Right)

    local defUnit_left
    local unitL = CreateGroup()
    GroupEnumUnitsInRange(unitL, Axe_Left_X, Axe_Left_Y, 200, null)
    for _ in _loop_() do
        defUnit_left = FirstOfGroup(unitL)
        if (nil == defUnit_left) then break end
        GroupRemoveUnit(unitL, defUnit_left)
        if(IsUnitOwnedByPlayer(defUnit_left, Player(11)) and 0 < GetUnitState(defUnit_left, UNIT_STATE_LIFE) and IsInTable(defUnit_left, A214_tarUnits[index]) == -1) then
            SetPhyDamage( unit, defUnit_left, damage )
            AddArrAny(A214_tarUnits[index], defUnit_left)
        end
    end
    GroupClear(unitL)
    DestroyGroup(unitL)

    local defUnit_right
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, Axe_Right_X, Axe_Right_Y, 200, null)
    for _ in _loop_() do
        defUnit_right = FirstOfGroup(unitG)
        if (nil == defUnit_right) then break end
        GroupRemoveUnit(unitG, defUnit_right)
        if(IsUnitOwnedByPlayer(defUnit_right, Player(11)) and 0 < GetUnitState(defUnit_right, UNIT_STATE_LIFE) and IsInTable(defUnit_right, A214_tarUnits[index]) == -1) then
            SetPhyDamage( unit, defUnit_right, damage )
            AddArrAny(A214_tarUnits[index], defUnit_right)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)


end

local function Axe_start()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A214_Timer_Arr)
    local number = A214_Number[index]
    local unit = Tower_ALL[index]
    local Axe_Left = A214_Axe_left[index]
    local Axe_Right = A214_Axe_right[index]
    if(nil == unit or 64 <= number) then
        A214_Clear(unit,Axe_Left,Axe_Right,index)
        return
    end
    if(32 == number) then
        A214_tarUnits[index] = {}
    end
    A214_SetLoc(unit)
    A214_Number[index] = number + 1
end

function A214_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    --设置单位所在点
    local unit_point =  GetUnitLoc(unit)
    local unit_x = GetUnitX(unit)
    local unit_y = GetUnitY(unit)
    --设置单位点到目标点的角度&设置英雄面向角度
    local angle = AngleBetweenPoints(unit_point,skillTarLoc)
    SetUnitFacing ( unit, math.floor(angle)) 
    --记录目标点位置（目标方向1300处）
    local loc_tarpoint_x = GetUnitX(unit) + 1200 * Cos(math.rad(angle))
    local loc_tarpoint_y = GetUnitY(unit) + 1200 * Sin(math.rad(angle))
    local tar_point = Location(loc_tarpoint_x,loc_tarpoint_y)
    --设置单位点到目标点之间两点距离
    local distance = DistanceBetweenPoints(unit_point,tar_point)
    local diatance_M = distance/3
    --兽王斧头辅助点
    local loc_Sw_Left = PolarProjectionBJ(GetUnitLoc(unit), 150.0, AngleBetweenPoints(unit_point,skillTarLoc) - 90.0)
    local loc_Sw_Right = PolarProjectionBJ(GetUnitLoc(unit), 150.0, AngleBetweenPoints(unit_point,skillTarLoc) + 90.0)
    --目标位置辅助点
    local loc_Mb_Left = PolarProjectionBJ(tar_point, 150.0, AngleBetweenPoints(skillTarLoc,unit_point) + 90.0)
    local loc_Mb_Right = PolarProjectionBJ(tar_point, 150.0, AngleBetweenPoints(skillTarLoc,unit_point) - 90.0)
    --辅助点中点
    local A214_Mi_point_Left = PolarProjectionBJ(loc_Sw_Left, I2R(diatance_M), AngleBetweenPoints(loc_Sw_Left,loc_Mb_Left))
    local Axe_Left_x = GetLocationX(A214_Mi_point_Left)
    local Axe_Left_y = GetLocationY(A214_Mi_point_Left)

    local A214_Mi_point_Right = PolarProjectionBJ(loc_Sw_Right, I2R(diatance_M), AngleBetweenPoints(loc_Sw_Right,loc_Mb_Right))
    local Axe_Right_x = GetLocationX(A214_Mi_point_Right)
    local Axe_Right_y = GetLocationY(A214_Mi_point_Right)
    --创建两个斧头马甲
    local Axe_left = CreateUnit(GetOwningPlayer(unit), GetId("q053"), GetUnitX(unit), GetUnitY(unit), (AngleBetweenPoints(unit_point,skillTarLoc)))
    UnitApplyTimedLife(Axe_left, GetId("BHwe"), 3)
    local Axe_right = CreateUnit(GetOwningPlayer(unit), GetId("q053"), GetUnitX(unit), GetUnitY(unit), (AngleBetweenPoints(unit_point,skillTarLoc)))
    UnitApplyTimedLife(Axe_right, GetId("BHwe"), 3)

    A214_Number[index] = 1
    local timer = CreateTimer()
    A214_Timer_Arr[index] = timer
    --两个斧头马甲
    A214_Axe_left[index] = Axe_left
    A214_Axe_right[index] = Axe_right
    --最终点
    Tar_point[index] = tar_point
    --两个中点
    Mid_point_Left[index] = A214_Mi_point_Left
    Mid_point_Right[index] = A214_Mi_point_Right
    --自己
    A214_unit[index] = unit
    A214_tarUnits[index] = {}
    --启动计时器
    TimerStart(timer, 0.03, true, Axe_start)

end