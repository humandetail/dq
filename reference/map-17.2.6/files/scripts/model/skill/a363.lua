local A363_DefUnitArr = {}
local A363_timerArr = {}
local A363_Num = {}
local A363_Hero = {}

local function A363_loop_end(timerIndex, heroIndex)
    if nil ~= A363_timerArr[heroIndex][timerIndex] then
        DestroyTimer(A363_timerArr[heroIndex][timerIndex])
    end
    local unit = A363_Hero[heroIndex][timerIndex]
    if nil ~= unit then
        local point = GetUnitLoc(unit)
        local skillid = "T582"
        if GetUnitTypeId(unit) == GetId('G331') then
            skillid = "T591"
        end
        local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, skillid, 1, 1.0 )
        SetUnitUserData(temp, heroIndex)

        for i,v in pairs(A363_DefUnitArr[heroIndex][timerIndex]) do
            if 0 < GetUnitState(v, UNIT_STATE_LIFE) and 800 >= GetDistance(unit, v ) then
                IssueTargetOrder( temp, "thunderbolt", v )
            end
        end
    end

    A363_DefUnitArr[heroIndex][timerIndex] = nil
    A363_Num[heroIndex][timerIndex] = nil
    A363_timerArr[heroIndex][timerIndex] = nil
    A363_Hero[heroIndex][timerIndex] = nil
end


local function A363_loop()
    local timer = GetExpiredTimer()
    local timerArr = nil
    local heroIndex = 0
    local timerIndex = 0
    for i,arr in pairs(A363_timerArr) do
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

    A363_Num[heroIndex][timerIndex] = A363_Num[heroIndex][timerIndex] + 1
    if 4 <= A363_Num[heroIndex][timerIndex] then

        A363_loop_end(timerIndex, heroIndex)
        return
    end


    local hero = A363_Hero[heroIndex][timerIndex]
    if nil ~= hero  then
        local level = GetUnitAbilityLevel(hero, GetId('A363'))
        --伤害
        local damage = (level * 0.5 ) * GetHeroInt(hero, true) + (level * 200 + 400)
        for i,v in pairs(A363_DefUnitArr[heroIndex][timerIndex]) do
            if 0 < GetUnitState(v, UNIT_STATE_LIFE) and 800 >= GetDistance(hero, v ) then
                if GetUnitTypeId(hero) == GetId('G331') then
                    CreateEffByUnit("A363_pifu.mdx", v, "head", 0.9, 1)
                else
                    CreateEffByUnit("shivasenchantment.mdx", v, "head", 0.9, 1)
                end
                SetMagicDamage( hero, v, damage )
            end
        end
    end
end

function A363_Action(unit, skillID, skillTarLoc)
    local index = GetUnitUserData(unit)
    local level = GetUnitAbilityLevel(unit, skillID)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local unitG = CreateGroup()
    local defUnit
    local defunitArr = {}
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 400, null)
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
            if GetUnitTypeId(unit) == GetId('G331') then
                CreateEffByUnit("A363_pifu.mdx", defUnit, "head", 0.9, 1)
            else
                CreateEffByUnit("shivasenchantment.mdx", defUnit, "head", 0.9, 1)
            end
        end
    end
    --清空和删掉单元组
    GroupClear(unitG)
    DestroyGroup(unitG)  

    local timer = CreateTimer()
    TimerStart(timer, 1, true, A363_loop)

    local timerArr = A363_timerArr[index]
    local coutArr = A363_DefUnitArr[index]
    local num = A363_Num[index]
    local hero = A363_Hero[index]

    if(nil == timerArr) then
        timerArr = {}
    end
    if(nil == hero) then
        hero = {}
    end
    if(nil == num) then
        num = {}
    end
    if(nil == coutArr) then
        coutArr = {}
    end
    AddArrAny(timerArr, timer)
    AddArrAny(coutArr, defunitArr)
    AddArrAny(num, 0)
    AddArrAny(hero, unit)
    A363_timerArr[index] = timerArr
    A363_DefUnitArr[index] = coutArr
    A363_Num[index] = num
    A363_Hero[index] = hero
end
