local japi = require 'jass.japi'
local loc_x
local loc_y
local maJia
local lifeTime
local Atk
local skinType
A079_Majia_Arr = {}
--半径 角度 圆心点
local function A079_Add_MaJia(distance,angle,skillTarLoc, unit)
    loc_x = GetLocationX(skillTarLoc) + distance * Cos(math.rad(angle))
    loc_y = GetLocationY(skillTarLoc) + distance * Sin(math.rad(angle))
    if(skinType == 1) then
        if(Has_A_Item(unit)) then
            maJia = CreateUnit(GetTriggerPlayer(), GetId('b140'),loc_x,loc_y, angle + 180)
           -- DisplayTextToForce(GetPlayersAll(),"有皮肤A杖")
        else
            maJia = CreateUnit(GetTriggerPlayer(), GetId('b118'),loc_x,loc_y, angle + 180)
           -- DisplayTextToForce(GetPlayersAll(),"有皮肤普通")
        end
    elseif 2 == skinType then
        if(Has_A_Item(unit)) then
            maJia = CreateUnit(GetTriggerPlayer(), GetId('b242'),loc_x,loc_y, angle + 180)
           -- DisplayTextToForce(GetPlayersAll(),"有皮肤A杖")
        else
            maJia = CreateUnit(GetTriggerPlayer(), GetId('b241'),loc_x,loc_y, angle + 180)
           -- DisplayTextToForce(GetPlayersAll(),"有皮肤普通")
        end
    else
        if(Has_A_Item(unit)) then
            maJia = CreateUnit(GetTriggerPlayer(), GetId('b139'),loc_x,loc_y, angle + 180)
           -- DisplayTextToForce(GetPlayersAll(),"无皮肤A杖")
        else
            maJia = CreateUnit(GetTriggerPlayer(), GetId('b117'),loc_x,loc_y, angle + 180)
           -- DisplayTextToForce(GetPlayersAll(),"无皮肤普通")
        end
    end
    japi.EXSetUnitMoveType( maJia, 0x01 )
    UnitApplyTimedLife(maJia, GetId("BHwe"), lifeTime)
    SetUnitState(maJia, ConvertUnitState(0x13), Atk)
    if(true == TxShow) then
        CreateEffByUnit("AZ_Monkeykingbattle_T_Mage.mdx", maJia, "origin", lifeTime)
    end
end

local function DelaMaJia_Arr(index)
    if nil ~=  A079_Majia_Arr[index] then
        A079_Majia_Arr[index] = nil
    end
end

function A079_Action(unit,skillTarLoc)
    local index = IsInTable(unit, Tower_ALL)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A079'))
    if nil ~= A079_Majia_Arr[index] then
        DelaMaJia_Arr(index)
    end
    if nil == A079_Majia_Arr[index] then

        A079_Majia_Arr[index] = {}
    end

    --判断是哪个皮肤
    if(GetUnitTypeId(unit) == GetId('G036')) then
        skinType = 1   --齐天大圣
    elseif GetUnitTypeId(unit) == GetId('G120') then
        skinType = 2   --至尊宝
    else
        skinType = 0   --裸体
    end
    lifeTime = 13
    Atk = 120 + GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13)) * (0.6 + skillLv*0.1)
    --DisplayTextToForce(GetPlayersAll(),"无皮肤普通"..Atk)
    for j = 1, 5, 1 do
        A079_Add_MaJia(400,72*j,skillTarLoc, unit)
        SetUnitUserData(maJia, index) 
        AddArrAny(A079_Majia_Arr[index], maJia)
    end
    
    for j = 1, 9, 1 do
        A079_Add_MaJia(800,40*j,skillTarLoc, unit)
        SetUnitUserData(maJia, index) 
        AddArrAny(A079_Majia_Arr[index], maJia)
    end
    delayTimeRunFunc(DelaMaJia_Arr, lifeTime, {index})

    local rate = 1--特效倍率,有A杖的话多放一圈猴子
    if(Has_A_Item(unit)) then
--[[         rate = 1.5
        for j = 1, 10, 1 do
            A079_Add_MaJia(1200,36*j,skillTarLoc)
            SetUnitUserData(maJia, index) 
        end ]]
    end
    --皮肤特效
    if(true == TxShow) then
        if(skinType == 1) then
            CreateEffAtLoc("AZ_HeroMonkeyking_R1_largecircle.MDX", skillTarLoc,lifeTime,rate)
        else
            CreateEffAtLoc("AZ_HeroMonkeyking2_R1_largecircle.MDX", skillTarLoc,lifeTime,rate)
        end
    end
end

