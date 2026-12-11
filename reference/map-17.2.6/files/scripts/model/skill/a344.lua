local japi = require "jass.japi"
--钩子马甲
local A344_Temp_Arr = {}
--1 angle  2 勾出去的极限 3 skillLoc 4 横坐标增长 5 纵坐标增长
local A344_Data_Arr = {}

local A344_timeArr = {}
--存灵魂受到的伤害，在灵魂死的时候返还给主体
local A344_Damage = {}
local A344_temp_eff = {}
local A344_ScaleFlag = {}

local GouZi_Frist = {}

A344_Boss_Arr = {}
A344_LinHun_Arr = {}

local A344_distance = 50
local A344_distanceMin = 3

local function A344_Level_Data(level)
    local A344_distanceMax = 18
    if 1 == level then
        A344_distanceMax = 18
    elseif 2 == level then
        A344_distanceMax = 23
    elseif 3 == level then
        A344_distanceMax = 28
    elseif 4 == level then
        A344_distanceMax = 33
    elseif 5 == level then
        A344_distanceMax = 38
    elseif 6 == level then
        A344_distanceMax = 43
    end
    return A344_distanceMax
end


local function Delete_Time(index)
    local timer = A344_timeArr[index]
    if nil ~= timer then
        DestroyTimer(timer)
        A344_timeArr[index] = nil
    end

end

--[[ local function A344_lighting_end(lighting)
    if(nil ~= lighting) then
        DestroyLightning(lighting)
    end
end ]]

local function Kill_LingHun(unit)
    if nil ~= unit then
        KillUnit(unit)
    end
end

local function Ling_Hun(defunit, index)
    local loc_X = GetUnitX(defunit)
    local loc_Y = GetUnitY(defunit)
    local defunit_id = GetUnitTypeId(defunit)
    local unit = Tower_ALL[index]
    local unit_LingHun = CreateUnit(Player(11), defunit_id, loc_X, loc_Y, 0)
    local scaleFlag = A344_ScaleFlag[index]
    scaleFlag = Get_UnitData_By_ID(defunit_id, "modelScale") * scaleFlag
    SetUnitScale(unit_LingHun,scaleFlag,scaleFlag,scaleFlag )

    delayTimeRunFunc(Kill_LingHun, 4, {unit_LingHun})
    if nil ~= GetUnitState(unit_LingHun, UNIT_STATE_MAX_MANA) then
        SetUnitState(unit_LingHun, UNIT_STATE_MANA, GetUnitState(unit_LingHun, UNIT_STATE_MAX_MANA))
    end
    if GetId("m999") == defunit_id or GetId("m998") == defunit_id then
        SetUnitState(unit_LingHun, UNIT_STATE_MAX_LIFE, 2000 * cur_monLv)
        SetUnitState(unit_LingHun, UNIT_STATE_LIFE, 2000 * cur_monLv)
    end 
    local SkillId = Get_UnitData_By_ID(GetUnitTypeId(unit_LingHun), "abilList")
    if nil ~= SkillId and "" ~= SkillId then
        local list = Split(SkillId, ',')  
        for i, v in ipairs(list) do
            UnitRemoveAbility(unit_LingHun, GetId(v))
        end
    end
    --这样他们就又是boss了 N534是海妖外壳  
    UnitAddAbility(unit_LingHun, GetId('N534'))
    --Boss本体 N534
    A344_Boss_Arr[index] = defunit
    --灵魂Boss
    A344_LinHun_Arr[index] = unit_LingHun
    SetUnitVertexColor(unit_LingHun, PercentTo255(255), PercentTo255(255), PercentTo255(255), PercentTo255(50))
    SetUnitUserData(unit_LingHun, GetUnitUserData(defunit))
    UnitApplyTimedLife(unit_LingHun, GetId("BHwe"), 4)
    CreateDamageTrig(unit_LingHun, -1)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit_LingHun), 0, 'T573', 1, 1, 'q001' )
    IssueTargetOrder( temp, "entanglingroots", unit_LingHun )
end

local function A344_Over(index)
--[[     local defunit = A344_Data_Arr[index][5]
    if nil ~= defunit then
        PauseUnit( defunit, false )
    end ]]
    Delete_Time(index)
    if nil ~= GouZi_Frist[index] then
        KillUnit(GouZi_Frist[index])
    end
    GouZi_Frist[index] = nil
    A344_Temp_Arr[index] = nil
    A344_Data_Arr[index] = nil
end
--判断有没有来到草地 IsTerrainPathable(GetLocationX(skillTarLoc), GetLocationY(skillTarLoc), PATHING_TYPE_BUILDABILITY) 
--用来判断周围有没有可以选取的英雄单位
local function Choose_Unit(unitG, loc_x, loc_y, index)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 150, null)
    local tarGetUnit = hasHero(unitG)
    local unit = Tower_ALL[index]
    if nil ~= tarGetUnit and nil ~= unit then
        local distance = DistanceBetweenPoints(GetUnitLoc(unit),GetUnitLoc(tarGetUnit))
   
        local scaleFlag = math.ceil((distance - 150) / 250) * 0.1 + 0.2
        if scaleFlag > 1 then
            scaleFlag = 1
        end
        A344_ScaleFlag[index] = scaleFlag

        local level = GetUnitAbilityLevel(unit, GetId('A344'))
        local damage = 800
        if 1 == level then
            damage = 800
        elseif 2 == level then
            damage = 1000
        elseif 3 == level then
            damage = 1500
        elseif 4 == level then
            damage = 2000
        elseif 5 == level then
            damage = 3000
        elseif 6 == level then
            damage = 4000
        end
        damage = damage * scaleFlag * 5 + GetUnitState(tarGetUnit, UNIT_STATE_MAX_LIFE) * 0.2
        --深渊boss  挑战boss   肉山被钩 伤害减少1/4
        if 2 == Game_Mode or IsShopBoss(tarGetUnit) or GetUnitTypeId(tarGetUnit) == GetId('mBOS') then 
            damage = damage * 0.5
        end
        damage = math.floor(damage)
        --A344_Data_Arr[index][5] = tarGetUnit
        SetPhyDamage( unit, tarGetUnit, damage )
        CreateEffByUnit("Objects\\Spawnmodels\\Orc\\Orcblood\\BattrollBlood.mdl", tarGetUnit, "head",2 ,2)
        --创建灵魂
        if  0 < GetUnitState(tarGetUnit, UNIT_STATE_LIFE) then
            Ling_Hun(tarGetUnit, index)
        end
        return distance
    end
    return 0
end

--444444444444444444444444444444444444444444444444444
local function Sup_Temp_Num()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A344_timeArr)
    local Len = GetArrRealLen(A344_Temp_Arr[index])
    local temp = A344_Temp_Arr[index][Len]
    local defunit = A344_LinHun_Arr[index]--A344_Data_Arr[index][5]
    local unitG = CreateGroup()
    local loc_x = GetUnitX(temp)
    local loc_y = GetUnitY(temp)
    local unit = Tower_ALL[index]

    if nil ~= defunit then
        -- 距离 6 * 50 = 300 码 的时候就把单位停下来不勾了
        if GetArrRealLen(A344_Temp_Arr[index]) > 3 then
            SetUnitPositionLoc(defunit, PolarProjectionBJ(GetUnitLoc(temp), 50, 180 + A344_Data_Arr[index][1]))
        --距离300码的时候添加闪电链
        elseif A344_distanceMin == GetArrRealLen(A344_Temp_Arr[index]) then
            local temp_1 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(defunit), 0, 'T574', 1, 4, 'q001' )
            IssueTargetOrder( temp_1, "drain", A344_Boss_Arr[index] )
            A344_temp_eff[index] = temp_1
        end
    elseif 5 < GetArrRealLen(A344_Temp_Arr[index]) then
        Choose_Unit(unitG, loc_x, loc_y, index)
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    if nil ~= GouZi_Frist[index] then
     SetUnitPositionLoc(GouZi_Frist[index], GetUnitLoc(temp))
    end
    KillUnit(temp)
    A344_Temp_Arr[index][Len] = nil
    if 0 == GetArrRealLen(A344_Temp_Arr[index]) then
        A344_Over(index)
    end
end

--33333333333333333333333333333333333333333
local function Add_Temp_Over(index)
    Delete_Time(index)

    local timer = CreateTimer()
    TimerStart(timer, 0.02, true, Sup_Temp_Num)
    A344_timeArr[index] = timer

end

--2222222222222222222222222222222222222222
local function Add_Temp_Num()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A344_timeArr)
    local unit = Tower_ALL[index]
    local unitG = CreateGroup()
    local loc_x = GetLocationX(A344_Data_Arr[index][3])
    local loc_y = GetLocationY(A344_Data_Arr[index][3])
    local skillLoc = Location(loc_x+ A344_Data_Arr[index][4], loc_y + A344_Data_Arr[index][5])
    local gouzi_name = 'q111'
    if GetUnitTypeId(unit) == GetId('G328') then
        gouzi_name = 'q114'
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillLoc, A344_Data_Arr[index][1], 'Avul', 1, 3, gouzi_name )
    if nil ~= GouZi_Frist[index] then
        SetUnitPositionLoc(GouZi_Frist[index], skillLoc)
    end
    AddArrAny(A344_Temp_Arr[index], temp)
    A344_Data_Arr[index][3] = skillLoc


    --判断伸出去的爪子150码有没有boss单位   前提是要超过3*50码 
    if A344_distanceMin < GetArrRealLen(A344_Temp_Arr[index]) and Choose_Unit(unitG, loc_x, loc_y, index) > 0 then
        Add_Temp_Over(index)
        GroupClear(unitG)
        DestroyGroup(unitG)
        return
    end
    --如果大于这个数量就0.02秒后收回
    local A344_distanceMax = A344_Data_Arr[index][2] 
    if A344_distanceMax <= GetArrRealLen(A344_Temp_Arr[index]) then 
        Add_Temp_Over(index)
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

--开始释放技能
function A344_Action(unit, skillTarLoc, skillID)
    local index = GetUnitUserData(unit)
    if nil ~= A344_timeArr[index] then          -- A344_timeArr[index] 钩子来去都用这一个定时器，会删除重启一次
        --一个保护函数 A344_Temp_Arr[index] A344_Data_Arr[index]都要等于nil
        A344_Over(index)
    end
    --如果之前的钩子产生的灵魂没死（4s）的话，就把他杀了，会进灵魂死亡函数把数组清空
    if nil ~= A344_LinHun_Arr[index] then
        KillUnit(A344_LinHun_Arr[index])
    end
    local unitLoc = GetUnitLoc(unit)
    local skillLoc = SomeSkillChooseLoc(unitLoc, skillTarLoc)
    local angle = GetNumDecimal(AngleBetweenPoints(unitLoc, skillTarLoc), 1)
    local angle_rad = math.rad(angle)
    local gouzi_name = 'q111'
    if GetUnitTypeId(unit) == GetId('G328') then
        gouzi_name = 'q114'
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillLoc, angle, 'Avul', 1, 2, gouzi_name )
    if GetUnitTypeId(unit) == GetId('G328') then
        gouzi_name = 'q113'
    end
    local gouzi = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillLoc, angle, 'Avul', 1, 4, gouzi_name)
    GouZi_Frist[index] = gouzi
    if nil == A344_Temp_Arr[index] or nil == A344_Data_Arr[index] then
        A344_Temp_Arr[index] = {}
        A344_Data_Arr[index] = {}
    end

    AddArrAny(A344_Temp_Arr[index], temp)
    local timer = CreateTimer()
    TimerStart(timer, 0.02, true, Add_Temp_Num)

    local level = GetUnitAbilityLevel(unit, GetId('A344')) 
    local A344_distanceMax = A344_Level_Data(level)
    A344_timeArr[index] = timer
    A344_Data_Arr[index][1] = angle
    A344_Data_Arr[index][2] = A344_distanceMax
    A344_Data_Arr[index][3] = skillLoc
    A344_Data_Arr[index][4] = Cos(angle_rad) * A344_distance
    A344_Data_Arr[index][5] = Sin(angle_rad) * A344_distance
end

--灵魂受到伤害进来存伤害，灵魂时间到了把伤害给本体
function A344_Storage_Damage(defUnit)
    local damage = japi.GetEventDamage(0)
    if nil == defUnit or nil == damage or 0 == damage then return end
    local index = IsInTable(defUnit, A344_LinHun_Arr)
    if nil == A344_Damage[index] then
        A344_Damage[index] = 0
    end
    if damage > GetUnitState(defUnit, UNIT_STATE_LIFE) then
        damage = GetUnitState(defUnit, UNIT_STATE_LIFE)
    end
    A344_Damage[index] = A344_Damage[index] + math.floor(damage)
end


function A344_LingHun_Dead(defUnit)
    if nil == defUnit then return end
    local index = IsInTable(defUnit, A344_LinHun_Arr)
    local Boss_Unit = A344_Boss_Arr[index]
    local unit = Tower_ALL[index]
    local damage = A344_Damage[index]
    local scaleFlag = A344_ScaleFlag[index]
    --scaleFlag(模型当前倍数) / 0.2(模型基础倍数) * 0.2(每倍伤害递增) + 0.5(基础传输50%)
    local damageFlag = scaleFlag + 0.5

    local lighting 
    local level = GetUnitAbilityLevel(unit, GetId('A344')) 
    if nil == damage then damage = 0 end
    --attempt to compare number with nil
    if nil ~= Boss_Unit and  0 < GetUnitState(Boss_Unit, UNIT_STATE_LIFE) and nil ~= unit and 0 < damage then
        if GetId("m999") == GetUnitTypeId(Boss_Unit) or GetId("m998") == GetUnitTypeId(Boss_Unit) then 
            damageFlag = damageFlag * 0.5
        end
        SetPhyDamage( unit, Boss_Unit, math.floor(damage * damageFlag))
        CreateEffByUnit("Objects\\Spawnmodels\\Orc\\Orcblood\\BattrollBlood.mdl", Boss_Unit, "head",1 ,1)
    end
    if nil ~= A344_temp_eff[index] then
        KillUnit(A344_temp_eff[index])
    end
    A344_ScaleFlag[index] = nil
    A344_temp_eff[index] = nil
    A344_Damage[index] = nil 
    A344_Boss_Arr[index] = nil 
    A344_LinHun_Arr[index] = nil 
end


function A344_Dead(unit)
    local index = GetUnitUserData(unit)
    if nil ~= A344_timeArr[index] then   
        A344_Over(index)
    end
    if nil ~= A344_LinHun_Arr[index] then
        KillUnit(A344_LinHun_Arr[index])
    end
end

function A344_Boss_Dead(deathUnit) 
    if nil == deathUnit then return end
    local index = IsInTable(deathUnit, A344_Boss_Arr)
    if nil ~= A344_LinHun_Arr[index] then
        KillUnit(A344_LinHun_Arr[index])
    end
end