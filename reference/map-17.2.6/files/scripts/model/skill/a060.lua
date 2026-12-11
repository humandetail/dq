A060_targetI = {}
A060_nowNumber = {}
A060_Units = {}
A060_DeUnits = {}
A060_Timer = {} 
local function SkillOnce(unit, defUnit )
    local point = GetUnitLoc(unit)
    --判断在数组中的位置 没得返回-1
    local index = IsInTable(unit, A060_Units)
    -- 单位所有者 单位或者目标坐标 角度 哪个马甲技能 单位原技能等级 几秒消失
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T053', GetUnitAbilityLevel(unit, GetId('A058')), 2 )
    -- 给一个标记  index值是技能施放者
    SetUnitUserData(temp, index)  
    -- 马甲对目标施法
    IssueTargetOrder( temp, "thunderbolt", defUnit)
    -- 在目标头上拉屎
    if(true == TxShow) then
        if(GetUnitTypeId(unit) == GetId('G096')) then
            CreateEffByUnit("Hero_OgreMagi_N2S_B_Target_Continue.mdx", defUnit, "head", 0.1,1)
            CreateEffByUnit("Hero_OgreMagi_N2S_D_Target.mdx", defUnit, "origin", 0.1,1)
            CreateEffByUnit("Hero_OgreMagi_N2S_F_Target.mdx", defUnit, "origin", 0.1,1)
        else
            CreateEffByUnit("Abilities\\Spells\\Other\\Incinerate\\FireLordDeathExplode.mdl", defUnit, "head", 1)
        end
    end
end
function A060_Action(defUnit)
    local unit = GetTriggerUnit()
    local level = GetUnitAbilityLevel(unit, GetId('A060'))
    local skillID = GetSpellAbilityId()
    local index = IsInTable(unit, Tower_ALL)
    local numRandom = GetRandomInt( 1, 100 )   
    --几重施法
    local number = math.ceil(numRandom / (100 / (level + 1))) 
    if(0 == number - 1) then
        return
    end
    if(nil ~= HasItem(unit, GetId('i318')) or nil ~= HasItem(unit, GetId('i319')) or nil ~= HasItem(unit, GetId('i320'))) then
        i318_Sign[index] = i318_Sign[index] + number - 1
        --DisplayTextToForce(GetPlayersAll(), "紫苑爆发"..number)
    end
    CreateTextTagByUnit("多重施法X" .. number, 0.03, unit)
    A060_nowNumber[index] = 1 
    A060_targetI[index] = number
    -- 火焰爆轰
    if(skillID == GetId('A058')) then
        local timer = A060_Timer[index]
        if(nil ~= timer) then
            A060_End(timer)
        end
        timer = CreateTimer()
        TimerStart(timer, 0.6, true, A060_Time_Over)
        A060_Timer[index] = timer
        A060_Units[index] = unit
        A060_DeUnits[index] = defUnit
        --SkillOnce(unit, defUnit)
    -- 嗜血术
    elseif (skillID == GetId('A059')) then
        local point = GetUnitLoc(unit)
        local unitFriend
        local loc_x = GetUnitX(defUnit)
        local loc_y = GetUnitY(defUnit)
        --创建一个单元组
        local unitG = CreateGroup()
        --把目标区域的单位放入这个单元组
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        --遍历这个单元组
        for _ in _loop_() do
            --使用单元组的第一个
            unitFriend = FirstOfGroup(unitG)
            --不满足条件就么了
            if (nil == unitFriend or A060_nowNumber[index] >= A060_targetI[index]) then break end
            --已经用完的移出单元组
            GroupRemoveUnit(unitG, unitFriend)
            --IsUnitOwnedByPlayer鉴定True则是敌人 反之则是友军 且不是目标
            if(IsUnitOwnedByPlayer(unitFriend, Player(11)) == false and unitFriend ~= defUnit) then
                A060_nowNumber[index] = A060_nowNumber[index] + 1
                local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T054', GetUnitAbilityLevel(unit, GetId('A059')), 1 )
                SetUnitUserData(temp, IsInTable(unit, Tower_ALL))  
                IssueTargetOrder( temp, "bloodlust", unitFriend )
            end
        end
        --清空和删掉单元组
        GroupClear(unitG)
        DestroyGroup(unitG)
    end 
end

function A060_Time_Over( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A060_Timer)
    local unit = A060_Units[index]
    local defUnit = A060_DeUnits[index]
    
    if(A060_nowNumber[index] >= A060_targetI[index] or nil == unit or nil == defUnit or 0 >= GetUnitState(defUnit, UNIT_STATE_LIFE)) then
        A060_End(timer)
        return
    end

    SkillOnce(unit, defUnit)
    A060_nowNumber[index] = A060_nowNumber[index] + 1
end

function A060_End(timer)
    local index = IsInTable(timer, A060_Timer)
    DestroyTimer(timer)
    A060_targetI[index] = nil
    A060_nowNumber[index] = nil
    A060_Units[index] = nil
    A060_DeUnits[index] = nil
    A060_Timer[index] = nil
end