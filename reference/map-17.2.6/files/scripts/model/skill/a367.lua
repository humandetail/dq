--[[ local Temp_ARR = {}

local A367_timerArr = {}
local A367_DataArr = {}

local MinArea = 400
local MaxArea = 800
local A367_distance = 100

local function Add_Temp_Num()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A367_timerArr)
    local unitG = CreateGroup()
    local loc_x = GetLocationX(A367_DataArr[index][3])
    local loc_y = GetLocationY(A367_DataArr[index][3])
    local skillLoc = Location(loc_x+ A367_DataArr[index][4], loc_y + A367_DataArr[index][5])
    
    if nil ~= Temp_ARR[index] then
        SetUnitPositionLoc(Temp_ARR[index], skillLoc)
    end
    A367_DataArr[index][3] = skillLoc


end


function A367_Action(unit, skillTarLoc, skillID)
    local index = GetUnitUserData(unit)

    local unitLoc = GetUnitLoc(unit)
    local skillLoc = SomeSkillChooseLoc(unitLoc, skillTarLoc)
    local angle = GetNumDecimal(AngleBetweenPoints(unitLoc, skillTarLoc), 1)
    local angle_rad = math.rad(angle)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillLoc, angle, 'Avul', 1, 2, 'q113' )
    Temp_ARR[index] = temp

    local timer = CreateTimer()
    TimerStart(timer, 0.02, true, Add_Temp_Num)
    A367_timerArr[index] = timer

    if nil == A367_DataArr[index] then
        A367_DataArr[index] = {}
    end
    A367_DataArr[index][1] = angle
    --A367_DataArr[index][2] = A344_distanceMax
    A367_DataArr[index][3] = skillLoc
    A367_DataArr[index][4] = Cos(angle_rad) * A367_distance
    A367_DataArr[index][5] = Sin(angle_rad) * A367_distance

end ]]
--icewindgroundfx.mdx

local A367_timerArr = {}
local A367_DefunitArr = {}
local A367_DataArr = {}

--Abilities\\Weapons\\ZigguratFrostMissile\\ZigguratFrostMissile.mdl 螺旋下降头
--Abilities\\Weapons\\LichMissile\\LichMissile.mdl 横着的冰块
--Objects\Spawnmodels\Demon\DemonLargeDeathExplode\DemonLargeDeathExplode.mdl
--plasmashot 爆炸单元 a    CreateEffAtLoc("T2401.mdl", skillTarLoc,1.5, 1.5)  MAX 3

local function A367_loop_end(timerIndex, heroIndex)
    if nil ~= A367_timerArr[heroIndex][timerIndex] then
        DestroyTimer(A367_timerArr[heroIndex][timerIndex])
    end

    A367_timerArr[heroIndex][timerIndex] = nil
    A367_DefunitArr[heroIndex][timerIndex] = nil
    A367_DataArr[heroIndex][timerIndex] = nil
end



local function A367_loop()
        local timer = GetExpiredTimer()
        local timerArr = nil
        local heroIndex = 0
        local timerIndex = 0
        for i,arr in pairs(A367_timerArr) do
            timerArr = arr
            timerIndex = IsInTable(timer, timerArr)
            if(-1 ~= timerIndex) then
                heroIndex = i
                break
            end
        end
        if(0 == heroIndex) then
            DestroyTimer(timer)
            return
        end
    
        A367_DataArr[heroIndex][timerIndex][4] = A367_DataArr[heroIndex][timerIndex][4] + 1
        if 8 < A367_DataArr[heroIndex][timerIndex][4] then
            A367_loop_end(timerIndex, heroIndex)
            return
        end
    
    
        local hero = A367_DataArr[heroIndex][timerIndex][3]
        --伤害
        local damage = A367_DataArr[heroIndex][timerIndex][2]

        if nil ~= hero and nil ~= damage then
            local percentage
            for i,v in pairs(A367_DefunitArr[heroIndex][timerIndex]) do
                if 0 < GetUnitState(v, UNIT_STATE_LIFE)  then
                    if 1 == Game_Mode or 2 == Game_Mode or IsShopBoss(v) or GetUnitTypeId(v) == GetId('mBOS') then
                        percentage = A367_DataArr[heroIndex][timerIndex][1]-- * 0.5
                    else
                        percentage = A367_DataArr[heroIndex][timerIndex][1]
                    end
                    if GetUnitState(v, UNIT_STATE_MAX_LIFE) * percentage >= GetUnitState(v, UNIT_STATE_LIFE)  then
                        UnitKillUnit( hero, v )
                    else
                        SetMagicDamage( hero, v, damage )
                    end
    
                end
            end
        end

end


local function A367_second(unit, skillTarLoc, skillID, distance, timenum)
    if nil == unit then return end
    local index = GetUnitUserData(unit)
    if 0 == index then return end
    local level = GetUnitAbilityLevel(unit, skillID)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local unitG = CreateGroup()
    local defUnit
    local defunitArr = {}

    local size = 1.5
    local area = 400
    if 4000 <= distance then
        size = 3
        area = 800
    elseif 3000 <= distance then
        size = 2.6
        area = 700
    elseif 2000 <= distance then
        size = 2.2
        area = 600
    elseif 1000 <= distance then
        size = 1.8
        area = 500
    end
    local damage_1 = GetUnitAbilityLevel(unit, skillID) * 500 + 500
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, area, null)
    for _ in _loop_() do
        --使用单元组的第一个
        defUnit = FirstOfGroup(unitG)
        --不满足条件就么了
        if (nil == defUnit) then break end
        --已经用完的移出单元组
        GroupRemoveUnit(unitG, defUnit)
        --IsUnitOwnedByPlayer鉴定True则是敌人 反之则是友军 且不是目标
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            AddArrAny(defunitArr, defUnit)
            CreateEffByUnit("plasmashot.mdx", defUnit, "chest", 8, 1)
            SetMagicDamage( unit, defUnit, damage_1 )
        end
    end
    --清空和删掉单元组 A367_DataArr
    GroupClear(unitG)
    DestroyGroup(unitG)  

    local timer = CreateTimer()
    TimerStart(timer, 1, true, A367_loop)

    local timerArr = A367_timerArr[index]
    if(nil == timerArr) then
        timerArr = {}
    end
    AddArrAny(timerArr, timer)
    A367_timerArr[index] = timerArr

    local defArr = A367_DefunitArr[index]
    if(nil == defArr) then
        defArr = {}
    end
    AddArrAny(defArr, defunitArr)
    A367_DefunitArr[index] = defArr

    local data = A367_DataArr[index]
    if(nil == data) then
        data = {}
    end
    local data_all = {}

    local Add_Int = math.floor(GetHeroInt(unit, true) * 0.0025)
    if 7 < Add_Int then
        Add_Int = 7
    end
    local percentage = (GetUnitAbilityLevel(unit, skillID) + 1 + Add_Int) * 0.01
    --1 百分比 2每秒伤害 3 unit 4 计数器
    data_all[1] = percentage
    data_all[2] = GetUnitAbilityLevel(unit, skillID) * 40 + 60
    data_all[3] = unit
    data_all[4] = 0
    AddArrAny(data, data_all)
    A367_DataArr[index] = data


    CreateEffAtLoc("T2401.mdl", skillTarLoc, 0.01, size)
end

local function A367_first(unit, skillTarLoc, skillID, distance, timenum)
    if nil == unit then return end
    local index = GetUnitUserData(unit)
    local unitLoc = GetUnitLoc(unit)

    local temp_1 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), unitLoc, 0, '', 1, 0.5,"q117" )
    local temp_2 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, '', 1, 0.5,"q116" )
    IssueTargetOrder( temp_1, "attack", temp_2 )

    delayTimeRunFunc(A367_second, timenum * 0.6, {unit, skillTarLoc, skillID, distance, timenum})
end

function A367_Action(unit, skillTarLoc, skillID)
    local index = GetUnitUserData(unit)
    local unitLoc = GetUnitLoc(unit)
    -- 单位所有者 单位或者目标坐标 角度 哪个马甲 单位原技能等级 几秒消失
    local temp_1 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), unitLoc, 0, '', 1, 0.5,"q115" )
    local temp_2 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, '', 1, 2,"q116" )
    IssueTargetOrder( temp_1, "attack", temp_2 )
    local distance = GetDistance(temp_1, temp_2 )
    local timenum = GetNumDecimal(distance * 0.007 * 0.1, 2)  -- distance/200 * 0.1
    delayTimeRunFunc(A367_first, timenum, {unit, skillTarLoc, skillID, distance, timenum})
end