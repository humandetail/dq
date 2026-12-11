--本体的幻象数量
A123_VisionNum = {} 
--幻象的本体的Index
A123_VisionIndex = {}
--幻象本身
A123_Vision = {}

function A123_Study(unit)
    if((GetUnitAbilityLevel(unit, GetId('A123')) == 1 or GetUnitAbilityLevel(unit, GetId('A255')) == 1) and false == IsUnitIllusion(unit))then
        local index = IsInTable(unit, Tower_ALL)
        A123_VisionNum[index] = 0
    end
end

function A123_Remove_HeroAgi(unit)
    local realUnit = unit
    realUnit = Tower_ALL[GetUnitUserData(unit)]
    SetHeroAgi(realUnit,GetHeroAgi(realUnit, false) - 50, true)
end

function A123_Add_HeroAgi(realUnit)
    SetHeroAgi(realUnit,GetHeroAgi(realUnit, false) + 50, true)
end

--幻象到时间消失
function Remove_Vision(unit)
    if(IsUnitIllusion(unit) == false)
    then
        return
    end
    A123_Remove_HeroAgi(unit)
    local index = IsInTable(unit, A123_Vision)
    if(index == -1)
    then
        --DisplayTextToForce(GetPlayersAll(), "没资格")
        return
    end
    local unitIndex = A123_VisionIndex[index]
    A123_VisionNum[unitIndex] = A123_VisionNum[unitIndex] - 1
    if(A123_VisionNum[unitIndex] <= 0 )
    then
        A123_VisionNum[unitIndex] = 0
    end
    A123_Vision[index] = nil
    A123_VisionIndex[index] = nil
    --DisplayTextToForce(GetPlayersAll(), "减去后等于"..A123_VisionNum[unitIndex])
end
--给幻象加入数组并且计数
function Add_Vision(unit,tempUnit)
    local index = IsInTable(unit, Tower_ALL)
    local VisionIndex = AddArrAny(A123_Vision, tempUnit)
    A123_VisionIndex[VisionIndex] = index
    A123_VisionNum[index] = A123_VisionNum[index] + 1
   -- DisplayTextToForce(GetPlayersAll(), "加上后等于"..A123_VisionNum[index])
end

--war3吃屎的BUG延迟召唤幻象
local A123_Timer_Attack = {}
--local A123_defUnit = {}
local A123_LocVision = {}
local function Create_Vision()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A123_Timer_Attack)
    local unit = Tower_ALL[index]
    --local defUnit = A123_defUnit[index]

    --local point = GetUnitLoc(defUnit)

    --为了不让放出的分身与真身重合的处理
    local point = PolarProjectionBJ(A123_LocVision[index], 100, GetRandomInt(1, 360))
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T134',1, 1,"q030")
    SetUnitUserData(temp, index)  
    IssueTargetOrderById(temp, 852274, unit)
    DestroyTimer(timer)
    A123_Timer_Attack[index] = nil
    --A123_defUnit[index] = nil
    A123_LocVision[index] = nil
end

function A123_Attack(attacker,defUnit)
    local index
    local unitIndex
    local A123_skillLv = GetUnitAbilityLevel(attacker, GetId('A123'))
    if(GetUnitTypeId(attacker) == GetId('G087')) then
        A123_skillLv = GetUnitAbilityLevel(attacker, GetId('A255'))
    end
    local A124_skillLv = GetUnitAbilityLevel(attacker, GetId('A124'))
    if(GetUnitTypeId(attacker) == GetId('G087')) then
        A124_skillLv = GetUnitAbilityLevel(attacker, GetId('A256'))
    end
    local randomNum = GetRandomInt(1, 100)
    local timer_Attack

    if(IsUnitIllusion(attacker))
    then
        if(A124_skillLv <= 0 or randomNum > (1 + A124_skillLv))
        then
            return
        end
--[[         index = IsInTable(attacker, A123_Vision)
        if(-1 == index)
        then
            --DisplayTextToForce(GetPlayersAll(), "不在")
            return
        end
        unitIndex = A123_VisionIndex[index] ]]

        unitIndex = GetUnitUserData(attacker)
        if(A123_VisionNum[unitIndex] >= A123_skillLv)
        then
            return
        end
       -- DisplayTextToForce(GetPlayersAll(), "分身复制")
        timer_Attack = CreateTimer()
        TimerStart(timer_Attack, 0, false, Create_Vision)
        A123_Timer_Attack[unitIndex] = timer_Attack
        --A123_defUnit[unitIndex] = defUnit 
        if(GetUnitTypeId(defUnit) ~= GetId('m999') and GetUnitTypeId(defUnit) ~= GetId('m998'))
        then
            A123_LocVision[unitIndex] = GetUnitLoc(attacker)
        else
            A123_LocVision[unitIndex] = GetUnitLoc(defUnit)
        end
        --Create_Vision(Tower_ALL[unitIndex],defUnit)
    else
        unitIndex = IsInTable(attacker, Tower_ALL)
        --并列自带的触发幻象概率
        local a123_Probability = 15
        if(randomNum > (a123_Probability + A124_skillLv) or A123_VisionNum[unitIndex] >= A123_skillLv)
        then
            return
        end

        timer_Attack = CreateTimer()
        TimerStart(timer_Attack, 0, false, Create_Vision)
        A123_Timer_Attack[unitIndex] = timer_Attack
        --A123_defUnit[unitIndex] = defUnit
        if(GetUnitTypeId(defUnit) ~= GetId('m999') and GetUnitTypeId(defUnit) ~= GetId('m998'))
        then
            A123_LocVision[unitIndex] = GetUnitLoc(attacker)
        else
            A123_LocVision[unitIndex] = GetUnitLoc(defUnit)
        end
        --Create_Vision(attacker,defUnit)
    end
end
