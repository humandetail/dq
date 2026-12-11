A112_Type ={}
A112_Level={}
A112_Count = {}
A112_SkillId = {"T121","T122","T123"}

local A112_BuffId = {GetId("B113"),GetId("B142"),GetId("B143")}
local function IsBuff(unit)
    for i, v in pairs(A112_BuffId) do
        if(GetUnitAbilityLevel(unit, v) > 0) then
            return true
        end
    end
    return false
end

local function GetA112_buffID(unit)
    local buffID = "" 
    if(GetUnitTypeId(unit) == GetId('G057')) then
        buffID = "B142"
    elseif(GetUnitTypeId(unit) == GetId('G058')) then
        buffID = "B143"
    else
        buffID = "B113"
    end
    return buffID
end

local function GetA112_SkillID(unit)
    local SkillID = "" 
    if(GetUnitTypeId(unit) == GetId('G057')) then
        SkillID = "A142"
    elseif(GetUnitTypeId(unit) == GetId('G058')) then
        SkillID = "A143"
    else
        SkillID = "A112"
    end
    return SkillID
end

local function GetA112_EffID(unit)
    local SkillID = "" 
    if(GetUnitTypeId(unit) == GetId('G057')) then
        SkillID = "T160"
    elseif(GetUnitTypeId(unit) == GetId('G058')) then
        SkillID = "T161"
    else
        SkillID = "T159"
    end
    return SkillID
end

--弟弟们卡蓝耗BUG修复
function A112_Study(unit)
   -- local index = IsInTable(unit, Tower_ALL)
    if(IsBuff(unit)) then
        IssueImmediateOrder( unit, "unimmolation" )
        IssueImmediateOrder( unit, "immolation" )
        return
    end
end

--过载主函数
function A112_Action(unit)
    local index = IsInTable(unit, Tower_ALL)
    if(index == nil or -1 == index) then
        DisplayTimedTextToPlayer(GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00请链接友方英雄单位。|r" )
        return
    end
end

--过载关闭
function A112_end(index)
    local timer = A111_timers[index]
    local defUnit = A111_113_tar[index]
    local skillId = A112_SkillId[A112_Type[index]]
    if(A112_Type[index] ~= nil)then
        if (A112_Type[index] == 3) then
            SetHeroInt(defUnit,GetHeroInt(defUnit,false)-70*(A112_Count[index]-1),true)
        else
            UnitRemoveAbility( defUnit, GetId(skillId))
        end
        UnitRemoveAbility( defUnit, GetId(GetA112_EffID(Tower_ALL[index])))
        A112_Type[index] = nil
        A112_Level[index] = nil
        A112_Count[index] = nil
    end
end

--进入过载效果判断函数
function A112_timer_loop(index)
    local unit = Tower_ALL[index]
    --如果没有buf那么消除属性
    if(1 ~= GetUnitAbilityLevel(unit, GetId(GetA112_buffID(unit))) or -1 == IsInTable(unit, Tower_ALL)) then
        A112_end(index)
        return
    end
    local defUnit = A111_113_tar[index]
    if(nil ~= defUnit) then
        UnitAddAbility(defUnit,GetId(GetA112_EffID(unit)))
    end

    local Level = GetUnitAbilityLevel(unit, GetId(GetA112_SkillID(unit))) 
    local Count = 100

    if (nil == A112_Type[index]) then
        A112_rate(index)
        return
    end
    --如果属性变化那么小精灵重新增加属性
    if(A112_Type[index] == 1 and  A112_Level[index] ~= math.floor((0.4+Level/10)*GetHeroStr(unit,true)/Count)) then
        if(30 > math.floor((0.4+Level/10)*GetHeroStr(unit,true)/Count) or A112_Level[index] ~= 29)then
            A112_rate(index)
        end
    elseif(A112_Type[index] == 2 and  A112_Level[index] ~= math.floor((0.4+Level/10)*GetHeroAgi(unit,true)/Count)) then
        if(30 > math.floor((0.4+Level/10)*GetHeroAgi(unit,true)/Count) or A112_Level[index] ~= 29)then
            A112_rate(index)
        end	
    elseif(A112_Type[index] == 3 and  A112_Level[index] ~= math.floor((0.4+Level/10)*GetHeroInt(unit,true)/Count)) then
        if(30 > math.floor((0.4+Level/10)*GetHeroInt(unit,true)/Count) or A112_Level[index] ~= 29)then
            A112_rate(index)
        end
    end
end

--传递值超过0.5向上取整
local function Round_Number(unit)
    local index = IsInTable(unit, Tower_ALL)
    local Level_Count
    --如果属性变化那么小精灵重新增加属性
    if(A112_Type[index] == 1) then
        Level_Count = GetHeroStr(unit,true)/100	
    elseif(A112_Type[index] == 2) then
        Level_Count = GetHeroAgi(unit,true)/100	
    elseif(A112_Type[index] == 3) then
        Level_Count = GetHeroInt(unit,true)/100
    end

    --上限保护
    if (29 < A112_Level[index]) then 
        A112_Level[index] = 29
    end
    A112_Count[index] = A112_Level[index] + 1
    if ( 0.5 < Level_Count - math.floor(Level_Count) and A112_Count[index] < 30) then
        A112_Count[index] = A112_Count[index] + 1 
    end
    --春季本 过载属性超过840
    if(A112_Count[index] > 12) then
        Mall_ActivityTask_Update(GetOwningPlayer(unit),2,(A112_Count[index] - 1) * 70)
    end
end

--过载加属性
function A112_rate(index)
    local defUnit = A111_113_tar[index]
    local unit = Tower_ALL[index]
    local Level = GetUnitAbilityLevel(unit, GetId(GetA112_SkillID(unit))) 
    local skillId
    if(A112_Type[index] ~= nil)
    then
        if( A112_Type[index] ~= 3)
        then
            skillId = A112_SkillId[A112_Type[index]]
            --移除技能
            UnitRemoveAbility( defUnit, GetId(skillId))
        else
            if(nil ~= A112_Count[index] and 1 ~= A112_Count[index]) then
                SetHeroInt(defUnit,GetHeroInt(defUnit,false)-70*(A112_Count[index]-1),true)
            end
        end
    end
    local Count = 100

    --判断被连接的友方单位书最高属性
    if (GetHeroStr(defUnit,true) > GetHeroAgi(defUnit,true))then 
        if (GetHeroStr(defUnit,true) > GetHeroInt(defUnit,true))then 
            --记录属性类型
            A112_Type[index] = 1
            --记录小精灵的属性等级
            A112_Level[index] = math.floor((0.4+Level/10)*GetHeroStr(unit,true)/Count)
            Round_Number(unit)
        else 
            A112_Type[index] = 3
            A112_Level[index] = math.floor((0.4+Level/10)*GetHeroInt(unit,true)/Count)
            Round_Number(unit)
        end
    else
        if (GetHeroAgi(defUnit,true) > GetHeroInt(defUnit,true))then 
            A112_Type[index] = 2
            A112_Level[index] = math.floor((0.4+Level/10)*GetHeroAgi(unit,true)/Count)
            Round_Number(unit)
        else 
            A112_Type[index] = 3
            A112_Level[index] = math.floor((0.4+Level/10)*GetHeroInt(unit,true)/Count)
            Round_Number(unit)
        end
    end
    --技能添加属性
    if (A112_Type[index] == 3) then
        SetHeroInt(defUnit,GetHeroInt(defUnit,false)+70*(A112_Count[index]-1),true)
    else
        skillId = A112_SkillId[A112_Type[index]]
        UnitAddAbility(defUnit,GetId(skillId))
        UnitMakeAbilityPermanent( defUnit, true, GetId(skillId))
        SetUnitAbilityLevel(defUnit, GetId(skillId),A112_Count[index])	
    end
end

