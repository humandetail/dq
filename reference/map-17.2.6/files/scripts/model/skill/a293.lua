local A293_Temp = {}
local A293_Angle = {}
local A293_Timer = {}
local A293_Number = {}
local A293_Damage = {}
local A293_SkinType = {}

local function A293_Stop_It(index)
    local timer = A293_Timer[index]
    if(nil ~= timer)then
        DestroyTimer(timer)
    end
    local temp = A293_Temp[index]
    if(nil ~= temp)then
        RemoveUnit(temp)
    end
    A293_Temp[index] = nil
    A293_Angle[index] = nil
    A293_Timer[index] = nil
    A293_Damage[index] = nil
    A293_Number[index] = nil
    A293_SkinType[index] = nil
end

local function A293_SetDamage(unit,temp,damage)
    SetMagicDamagePoint( unit,0,300,GetUnitX(temp),GetUnitY(temp), damage)
    if Has_A_Item(unit) then
        Item_Skill_Action(unit)
    end
end

local function A293_Set_Out()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A293_Timer)
    local unit = Tower_ALL[index]
    local skinType = A293_SkinType[index]
    --陨石开始滚动
    local temp = A293_Temp[index]
    local angle = A293_Angle[index]
    SetUnitX(temp,GetUnitX(temp) + 75 * Cos(math.rad(angle)))
    SetUnitY(temp,GetUnitY(temp) + 75 * Sin(math.rad(angle)))

    if true == TxShow then
        if 1 == skinType then
            CreateEffAtLoc("Hero_Invoker_N3S_D_Boom.mdx", GetUnitLoc(temp), 1, 1) 
            CreateEffAtLoc("Hero_Invoker_N3S_D_Born.mdx", GetUnitLoc(temp), 1, 1) 
            CreateEffAtLoc("Objects\\Spawnmodels\\Other\\NeutralBuildingExplosion\\NeutralBuildingExplosion.mdl", GetUnitLoc(temp), 1, 1) 
        else
            CreateEffAtLoc("Objects\\Spawnmodels\\Other\\NeutralBuildingExplosion\\NeutralBuildingExplosion.mdl", GetUnitLoc(temp), 1, 1) 
        end
    end

    A293_Number[index] = A293_Number[index] - 1
    local singleNum = math.fmod(A293_Number[index],2)
    --伤害函数 
    if 0 == singleNum then
        local damage = A293_Damage[index]
        A293_SetDamage(unit,temp,damage)
    end
    if A293_Number[index] <= 0 then
        A293_Stop_It(index)
    end
end

local function A293_Vest(index,unit,point,angle,skinType,thunderLv,fireLv)
    --陨石
    local tempname = 'q079'
    if 1 == skinType then
        tempname = 'q088'
    end
    local temp = CreateUnit( GetOwningPlayer(unit), GetId(tempname), GetLocationX(point),GetLocationY(point), angle)
    --滚动距离
    local number = (300 + thunderLv * 150)/75 
    local unitInt = GetHeroInt(unit, true)
    local damage = (3 + 1.5 * fireLv) * unitInt + 2500
    local timer = A293_Timer[index]
    if nil ~= timer then
        A293_Stop_It(index)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.1, true, A293_Set_Out)
    A293_Timer[index] = timer
    A293_Temp[index] = temp
    A293_Angle[index] = angle
    A293_Damage[index] = damage
    A293_Number[index] = number
    A293_SkinType[index] = skinType
    --撞击伤害给双倍
    A293_SetDamage(unit,temp,2*damage)
end

function A293_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)

    local skinType
    local iceLv
    local thunderLv
    local fireLv
    skinType,iceLv,thunderLv,fireLv = GetBallLvToUnit(unit)

    local angle = AngleBetweenPoints(GetUnitLoc(unit),skillTarLoc)
    --陨石从天而降的特效
    local tempname = 'q078'
    local temptime = 60

    if 1 == skinType then
        tempname = 'q087'
        temptime = 100
    end
    local temp = CreateUnit( GetOwningPlayer(unit), GetId(tempname), GetLocationX(skillTarLoc),GetLocationY(skillTarLoc), angle)
    SetUnitTimeScalePercent(temp,temptime)
    UnitApplyTimedLife(temp, GetId("BHwe"), 1.5)

    delayTimeRunFunc(A293_Vest,1.5,{index,unit,skillTarLoc,angle,skinType,thunderLv,fireLv})
end