local A376_Timer = {}
local A376_data = {}
local A376_second =  {}
local A376_abilityCD =  {}
local A376_Flag = {}
local japi = require "jass.japi"

local function A379_cd(unit)
    local index = IsInTable(unit, Tower_ALL)
    local abilityCD = A376_abilityCD[index]
    UnitAddAbility(unit, GetId('A379'))
    UnitRemoveAbility(unit, GetId('A379'))
    local A376_cd = 8
    local abilityCD = abilityCD * 0.02
    A376_cd = A376_cd - abilityCD
    if A376_cd < 0 then
        A376_cd = 0
    end
    if 0 < GetUnitAbilityLevel(unit, GetId('B282')) then
        A376_cd = math.ceil(A376_cd * 0.8)
    end
    japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('A376')), 1, A376_cd)
end

local function A376_Timer_End(index)
    local timer = A376_Timer[index]
    local unit = Tower_ALL[index]
    local temp = A376_data[index][1] 
    if nil ~= timer then
        DestroyTimer(timer)
    end
    RemoveUnit(temp)
    A379_cd(unit)
    A376_Timer[index] = nil
    A376_data[index] = nil
    A376_second[index] = nil
    A376_abilityCD[index] = nil
    A376_Flag[index] = nil
end

local function A376_damage(unit,skillTarLoc,second,index,damage)
    local level = GetUnitAbilityLevel(unit, GetId('A378'))
    local point = GetUnitLoc(unit)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    if  nil ~= second then
        second = second + 1
        --0.5秒造成一次伤害
        if 0 == ModuloReal(second, 25) then 
            local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T601', level, 0.5)
            local unitG = CreateGroup()
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 300, null)
            local mon
            for _ in _loop_() do
                mon = FirstOfGroup(unitG)
                if (nil == mon) then break end
                GroupRemoveUnit(unitG, mon)
                if IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE) then 
                    CreateEffByUnit("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl", mon, "chest", 1)
                    IssueTargetOrder( temp, "slow", mon )
                    second = 0
                end
                --砍树
                A380_Kill_Tree(unit, mon)
            end
            GroupClear(unitG)
            DestroyGroup(unitG)   
            SetPhyDamagePoint(unit, 0, 300, loc_x, loc_y, damage)    
        end 
        --开启了自动施法回自动关闭技能
        if second >= 150 and 0 < GetUnitAbilityLevel(unit, GetId('B012')) then
            A376_Flag[index] = false
        end
        A376_second[index] = second 
    end
end

local function A376_TimerLoop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A376_Timer)
    local unit = Tower_ALL[index]
    local second = A376_second[index]
    local abilityCD = A376_abilityCD[index]
    local temp = A376_data[index][1] 
    local changeX = A376_data[index][2] 
    local changeY = A376_data[index][3] 
    local DistanceNum = A376_data[index][4] 
    local damage = A376_data[index][5] 
    local level = GetUnitAbilityLevel(unit, GetId('A378'))
    local mana = 0.1 + 0.1 * level
    local flag = A376_Flag[index]
    A376_damage(unit,GetUnitLoc(temp),second,index,damage)
    abilityCD = abilityCD + 1
    A376_abilityCD[index] = abilityCD
    DistanceNum = DistanceNum - 1
    A376_data[index][4] = DistanceNum 

    local distance = DistanceBetweenPoints(GetUnitLoc(temp),GetUnitLoc(unit))
    if flag then
        if 0 < DistanceNum then 
            local x1 = GetUnitX(temp)
            local y1 = GetUnitY(temp)
            local x2 = x1 + changeX 
            local y2 = y1 + changeY
            SetUnitX( temp, x2) 
            SetUnitY( temp, y2) 
        end

        SetUnitState(unit,UNIT_STATE_MANA , GetUnitState(unit, UNIT_STATE_MANA) - mana ) 
        if 0 >= GetUnitState(unit, UNIT_STATE_MANA) or distance > 2000 then 
            A376_Flag[index] = false
        end
    else
        local angle = AngleBetweenPoints(GetUnitLoc(unit),GetUnitLoc(temp))
        local changeX = 30 * Cos(math.rad(angle))
        local changeY = 30 * Sin(math.rad(angle))
        if distance > 30 then 
            local x1 = GetUnitX(temp)
            local y1 = GetUnitY(temp)
            local x2 = x1 - changeX 
            local y2 = y1 - changeY
            SetUnitX( temp, x2) 
            SetUnitY( temp, y2) 
        else
            A376_Timer_End(index)
        end
    end
end

--收回锯齿
function A378_Action(unit)
    local index = IsInTable(unit, Tower_ALL)
    A376_Flag[index] = false
end

function A376_Action(unit, skillTarLoc)
    local index = GetUnitUserData(unit)
    --移动马甲
    local tempID = "q142"
    if(GetUnitTypeId(unit) == GetId('G332')) then
        tempID = "q145"
    end
    local temp = CreateUnit(GetOwningPlayer(unit), GetId(tempID), GetUnitX(unit), GetUnitY(unit), 0 )
    --设置单位所在点
    local UnitPoint = GetUnitLoc(unit)
    --设置单位点到目标点的角度&设置英雄面向角度
    local angle = AngleBetweenPoints(UnitPoint,skillTarLoc)
    SetUnitFacing (unit, math.floor(angle)) 
    --两点间距离
    local distance = DistanceBetweenPoints(UnitPoint,skillTarLoc)
    --移动次数
    local DistanceNum = math.floor(distance/30 + 0.5)
    local changeX = 30 * Cos(math.rad(angle))
    local changeY = 30 * Sin(math.rad(angle))
    --判读伤害
    local second = 0
    --冷却时间
    local abilityCD = 0


    UnitAddAbility(unit, GetId('A377'))
    UnitRemoveAbility(unit, GetId('A377'))
    UnitMakeAbilityPermanent( unit, true, GetId("A378") )

    local level = GetUnitAbilityLevel(unit, GetId('A378'))
    local damage = ((GetHeroStr(unit, true) + GetHeroAgi(unit, true) + GetHeroInt(unit, true)) * level) + (level * 300) * 0.5 

    local timer = CreateTimer()
    TimerStart(timer, 0.02, true, A376_TimerLoop)
    A376_Timer[index] = timer
    A376_abilityCD[index] = abilityCD
    A376_second[index] = second
    A376_Flag[index] = true
    A376_data[index] = {}
    A376_data[index][1] = temp
    A376_data[index][2] = changeX
    A376_data[index][3] = changeY
    A376_data[index][4] = DistanceNum
    A376_data[index][5] = damage
end