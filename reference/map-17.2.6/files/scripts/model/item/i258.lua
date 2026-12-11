local RandomSkill_List = {
    {"P201", "|cffEE7621力量祝福|r"},
    {"P202", "|cffEE7621敏捷祝福|r"},
    {"P203", "|cffEE7621智力祝福|r"},
    {"P204", "|cffEE7621全能祝福|r"},
    {"P205", "|cffEE7621狂怒|r"},
    {"P206", "|cffEE7621神速|r"},
    {"P207", "|cffEE7621噬魂|r"},
    {"P208", "|cffEE7621自在极意|r"},
    {"P209", "|cffEE7621破灭之力|r"},
    {"P210", "|cffEE7621死亡之力|r"},
    {"P211", "|cffEE7621神秘之力|r"},
    {"P212", "|cffEE7621觉醒之力|r"},
    --{"P213", "|cffEE7621雷霆|r"},
    {"P214", "|cffEE7621疾风|r"},
    {"P215", "|cffEE7621双刃|r"},
   -- {"P216", "|cffEE7621无畏|r"},
    {"P217", "|cffEE7621圣佑|r"},
    {"P218", "|cffEE7621梦魇|r"},
    {"P219", "|cffEE7621破甲|r"},
    {"P220", "|cffEE7621长生|r"},
    {"P221", "|cffEE7621冥想|r"},
    {"P222", "|cffEE7621玲珑|r"},
    ------------特殊不参与随机---------------
    {"P200", "|cffEE7621等级压制|r"}
}

local StarColor = {
    "|cffffffff1★|r",
    "|cffffffff2★|r",
    "|cff66CD003★|r",
    "|cff66CD004★|r",
    "|cff5CACEE5★|r",
    "|cff5CACEE6★|r",
    "|cffEE76217★|r",
    "|cffEE76218★|r",
    "|cffCD26269★|r",
    "|cffEE000010★|r"
}

--获取随机的技能编号（需要排除掉最后一个）
local function GetRandomSkillIndex()
    local i = GetRandomInt(1,#RandomSkill_List-1)
    return i
end

--获取已有的技能ID
local function GetSkillId(unit)
    for i = 1, #RandomSkill_List do
        local skillId = RandomSkill_List[i][1]
        if (GetUnitAbilityLevel(unit, GetId(skillId)) > 0) then
            return skillId
        end
    end
    return 0
end

--获取已有的技能编号
local function GetSkillIndex(unit)
    for i = 1, #RandomSkill_List do
        local skillId = RandomSkill_List[i][1]
        if (GetUnitAbilityLevel(unit, GetId(skillId)) > 0) then
            return i
        end
    end
    return 0
end

--获取随机的技能等级
local function GetSkillLv()
    local skillLv = 1
    local randomNum = GetRandomInt(1,100)
    local lvRandom = GetRandomInt(1,6)
    if( 98 < randomNum) 
    then
        if( 5 < lvRandom)
        then
            skillLv = 10
        else
            skillLv = 9
        end
    elseif( 92 < randomNum) 
    then
        if( 4 < lvRandom)
        then
            skillLv = 8
        else
            skillLv = 7
        end
    else
        skillLv = lvRandom
    end
    return skillLv
end
--升星的英雄，升星的技能等级，升星的技能位置。
local function ShowNotice(unit,skillLv,index)
    local player = GetOwningPlayer(unit)
    if(skillLv > 6)
    then
        local str = ""
        if(skillLv == 10)
        then
            str = "|cffEE0000天下无双"
            --刀圈秋季本 登峰造极
            Mall_ActivityTask_Update_Autumn(player,7, 1)
            --刀圈夏季战令 天赋异禀
            Mall_ActivityTask_Update_Sum(player,8,1)
        elseif(skillLv == 9)
        then
            str = "|cffCD2626傲视群雄"
            --刀圈夏季战令 天赋异禀
            Mall_ActivityTask_Update_Sum(player,8,1)
        elseif(skillLv == 8)
        then
            str = "|cffEE7621所向披靡"
        --刀圈夏季战令 天赋异禀
        Mall_ActivityTask_Update_Sum(player,8,1)
        elseif(skillLv == 7)
        then
            str = "|cffEE7621时来运转"
            --刀圈春季战令 天赋王者
            Mall_ActivityTask_Update_Spring(player,6,1)
        end
        local content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "的英雄"..str.."|cffffffff，获得|r"..StarColor[skillLv].."技能|cffffcc00等级压制 - "..RandomSkill_List[index][2].."|r"
        DisplayTextToAll(content, 5)
    else
        DisplayTextToPlayer(player, 0, 0, "您的英雄".. GetUnitName(unit).."获得"..StarColor[skillLv].."技能|cffffcc00等级压制 - "..RandomSkill_List[index][2].."|r")
    end
end

--给用错的返还道具
local function returnItem(item,worker)
    UnitAddItem( worker, CreateItem(GetId(item), GetUnitX(worker), GetUnitY(worker)) )
end

--统一的换技能时候的处理
local function changeSkill(unit,old_SkillId,skillId,skillLv)
    local old_SkillLv = GetUnitAbilityLevel(unit, GetId(old_SkillId))

    UnitRemoveAbility( unit, GetId(old_SkillId))
    UnitAddAbility(unit,GetId(skillId))
    UnitMakeAbilityPermanent( unit, true, GetId(skillId) )
    SetUnitAbilityLevel(unit, GetId(skillId),skillLv)
    
    --双刃
    if(old_SkillId == "P215") then
        UnitRemoveAbility( unit, GetId("T116"))
        UnitRemoveAbility( unit, GetId("T114"))
    end
    if(skillId == "P215") then
        UnitAddAbility(unit,GetId("T116"))
        UnitMakeAbilityPermanent( unit, true, GetId("T116") )
        SetUnitAbilityLevel(unit, GetId("T116"),skillLv)
        UnitAddAbility(unit,GetId("T114"))
        UnitMakeAbilityPermanent( unit, true, GetId("T114") )
        SetUnitAbilityLevel(unit, GetId("T114"),skillLv)
    end
    --长生
    if(old_SkillId == "P220") then
        UnitRemoveAbility( unit, GetId("T232"))
        UnitRemoveAbility( unit, GetId("T233"))
        UnitRemoveAbility( unit, GetId("T234"))
        UnitRemoveAbility( unit, GetId("T235"))
        UnitRemoveAbility( unit, GetId("T236"))
        UnitRemoveAbility( unit, GetId("T237"))
        UnitRemoveAbility( unit, GetId("T238"))
        UnitRemoveAbility( unit, GetId("T239"))
        UnitRemoveAbility( unit, GetId("T240"))
        UnitRemoveAbility( unit, GetId("T241"))
    end
    if(skillId == "P220") then
        if(1 == skillLv) then
            UnitAddAbility(unit,GetId("T232"))
            UnitMakeAbilityPermanent( unit, true, GetId("T232") )
        elseif (2 == skillLv) then
            UnitAddAbility(unit,GetId("T233"))
            UnitMakeAbilityPermanent( unit, true, GetId("T233") )
        elseif (3 == skillLv) then
            UnitAddAbility(unit,GetId("T234"))
            UnitMakeAbilityPermanent( unit, true, GetId("T234") )
        elseif (4 == skillLv) then
            UnitAddAbility(unit,GetId("T235"))
            UnitMakeAbilityPermanent( unit, true, GetId("T235") )
        elseif (5 == skillLv) then
            UnitAddAbility(unit,GetId("T236"))
            UnitMakeAbilityPermanent( unit, true, GetId("T236") )  
        elseif (6 == skillLv) then
            UnitAddAbility(unit,GetId("T237"))
            UnitMakeAbilityPermanent( unit, true, GetId("T237") )
        elseif (7 == skillLv) then
            UnitAddAbility(unit,GetId("T238"))
            UnitMakeAbilityPermanent( unit, true, GetId("T238") )
        elseif (8 == skillLv) then
            UnitAddAbility(unit,GetId("T239"))
            UnitMakeAbilityPermanent( unit, true, GetId("T239") )
        elseif (9 == skillLv) then
            UnitAddAbility(unit,GetId("T240"))
            UnitMakeAbilityPermanent( unit, true, GetId("T240") )
        elseif (10 == skillLv) then
            UnitAddAbility(unit,GetId("T241"))
            UnitMakeAbilityPermanent( unit, true, GetId("T241") )
        else
        end
    end

    --冥想
    if(old_SkillId == "P221") then
        UnitRemoveAbility( unit, GetId("T242"))
        UnitRemoveAbility( unit, GetId("T243"))
        UnitRemoveAbility( unit, GetId("T244"))
        UnitRemoveAbility( unit, GetId("T245"))
        UnitRemoveAbility( unit, GetId("T246"))
        UnitRemoveAbility( unit, GetId("T247"))
        UnitRemoveAbility( unit, GetId("T248"))
        UnitRemoveAbility( unit, GetId("T249"))
        UnitRemoveAbility( unit, GetId("T250"))
        UnitRemoveAbility( unit, GetId("T251"))
    end
    if(skillId == "P221") then
        if(1 == skillLv) then
            UnitAddAbility(unit,GetId("T242"))
            UnitMakeAbilityPermanent( unit, true, GetId("T242") )
        elseif (2 == skillLv) then
            UnitAddAbility(unit,GetId("T243"))
            UnitMakeAbilityPermanent( unit, true, GetId("T243") )
        elseif (3 == skillLv) then
            UnitAddAbility(unit,GetId("T244"))
            UnitMakeAbilityPermanent( unit, true, GetId("T244") )
        elseif (4 == skillLv) then
            UnitAddAbility(unit,GetId("T245"))
            UnitMakeAbilityPermanent( unit, true, GetId("T245") )
        elseif (5 == skillLv) then
            UnitAddAbility(unit,GetId("T246"))
            UnitMakeAbilityPermanent( unit, true, GetId("T246") )  
        elseif (6 == skillLv) then
            UnitAddAbility(unit,GetId("T247"))
            UnitMakeAbilityPermanent( unit, true, GetId("T247") )
        elseif (7 == skillLv) then
            UnitAddAbility(unit,GetId("T248"))
            UnitMakeAbilityPermanent( unit, true, GetId("T248") )
        elseif (8 == skillLv) then
            UnitAddAbility(unit,GetId("T249"))
            UnitMakeAbilityPermanent( unit, true, GetId("T249") )
        elseif (9 == skillLv) then
            UnitAddAbility(unit,GetId("T250"))
            UnitMakeAbilityPermanent( unit, true, GetId("T250") )
        elseif (10 == skillLv) then
            UnitAddAbility(unit,GetId("T251"))
            UnitMakeAbilityPermanent( unit, true, GetId("T251") )
        else
        end
    end
    
    --无畏
    if(old_SkillId == "P216") then
        UnitRemoveAbility( unit, GetId("T115"))
    end
    if(skillId == "P216") then
        UnitAddAbility(unit,GetId("T115"))
        UnitMakeAbilityPermanent( unit, true, GetId("T115") )
        SetUnitAbilityLevel(unit, GetId("T115"),skillLv)
    end

end

function i258_SkillRandom(worker,unit)
    local player = GetOwningPlayer(unit)
    local old_SkillId = GetSkillId(unit)

    if(player ~= GetOwningPlayer(worker)) then
        --无法给别人用
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该物品无法对非自己的英雄使用|r")
        returnItem('i258',worker)
        return
    end

    if(old_SkillId == 0) then
        --提示下，未拥有等级压制技能
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该英雄未拥有技能-等级压制|r")
        returnItem('i258',worker)
        return
    end
    
    local skillLv = GetSkillLv()
    --local skillIndex = GetRandomInt(1,SkillId_List[2] - SkillId_List[1])
    local skillIndex = GetRandomSkillIndex()
    local skillId = RandomSkill_List[skillIndex][1]
    changeSkill(unit,old_SkillId,skillId,skillLv)
    --高星发个公告
    ShowNotice(unit,skillLv,skillIndex)
    --刀圈冬季本 神能之赐
    Mall_ActivityTask_Update_Winter(GetOwningPlayer(unit),8,1)
end

function i258_StarUp(worker,unit)
    local player = GetOwningPlayer(unit)
    if(player ~= GetOwningPlayer(worker)) then
        --无法给别人用
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该物品无法对非自己的英雄使用|r")
        returnItem('i259',worker)
        return
    end
    --local skillId = GetSkillId(unit)
    local skillIndex = GetSkillIndex(unit)
    if(skillIndex == 0) 
    then
        --提示下，未拥有等级压制技能
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该英雄未拥有高级形态的等级压制|r")
        returnItem('i259',worker)
        return
    end
    local skillId = RandomSkill_List[skillIndex][1]

 --   DisplayTextToPlayer(player, 0, 0, skillId)

    if(skillId == "P200")
    then
        --提示下，初始的无法升星
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621初级等级压制无法升星|r")
        returnItem('i259',worker)
        return
    end
    local skillLv = GetUnitAbilityLevel(unit, GetId(skillId))
    local randomNum = GetRandomInt(1,100)
    if(skillLv == 10) 
    then
        --提示下，满级无法升星
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该技能星级已满|r")
        returnItem('i259',worker)
        return
    elseif(skillLv == 9) 
    then
        if(92 < randomNum)
        then
            skillLv = skillLv + 1
            DisplayTextToPlayer(player, 0, 0, "|cff66CD00升星成功|r")
        else
            --提示下 升星失败
            DisplayTextToPlayer(player, 0, 0, "|cffEE0000升星失败|r")
            CreateEffByUnit("ShenNengZhiShu.mdx", unit, "head", 1)
            return
        end
    elseif(skillLv == 8) 
    then
        if(88 < randomNum)
        then
            skillLv = skillLv + 1
            DisplayTextToPlayer(player, 0, 0, "|cff66CD00升星成功|r")
        else
            --提示下 升星失败
            DisplayTextToPlayer(player, 0, 0, "|cffEE0000升星失败|r")
            CreateEffByUnit("ShenNengZhiShu.mdx", unit, "head", 1)
            return
        end
    elseif(skillLv == 7) 
    then
        if(68 < randomNum)
        then
            skillLv = skillLv + 1
            DisplayTextToPlayer(player, 0, 0, "|cff66CD00升星成功|r")
        else
            --提示下 升星失败
            DisplayTextToPlayer(player, 0, 0, "|cffEE0000升星失败|r")
            CreateEffByUnit("ShenNengZhiShu.mdx", unit, "head", 1)
            return
        end
    elseif(skillLv == 6) 
    then
        if(25 < randomNum)
        then
            skillLv = skillLv + 1
            DisplayTextToPlayer(player, 0, 0, "|cff66CD00升星成功|r")
        else
            --提示下 升星失败
            DisplayTextToPlayer(player, 0, 0, "|cffEE0000升星失败|r")
            CreateEffByUnit("ShenNengZhiShu.mdx", unit, "head", 1)
            return
        end
    else
        skillLv = skillLv + 1
    end
    CreateEffByUnit("SSZYeff1.mdx", unit, "origin", 1)
    changeSkill(unit,skillId,skillId,skillLv)
    --高星发个公告
    ShowNotice(unit,skillLv,skillIndex)
end

function i264_StarUp(worker,unit)
    local player = GetOwningPlayer(unit)
    if(player ~= GetOwningPlayer(worker)) then
        --无法给别人用
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该物品无法对非自己的英雄使用|r")
        returnItem('i264',worker)
        return
    end
    --local skillId = GetSkillId(unit)
    local skillIndex = GetSkillIndex(unit)
    if(skillIndex == 0) 
    then
        --提示下，未拥有等级压制技能
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该英雄未拥有高级形态的等级压制|r")
        returnItem('i264',worker)
        return
    end
    local skillId = RandomSkill_List[skillIndex][1]

 --   DisplayTextToPlayer(player, 0, 0, skillId)

    if(skillId == "P200")
    then
        --提示下，初始的无法升星
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621初级等级压制无法升星|r")
        returnItem('i264',worker)
        return
    end
    local skillLv = GetUnitAbilityLevel(unit, GetId(skillId))
    skillLv = skillLv + 1
    CreateEffByUnit("SSZYeff1.mdx", unit, "origin", 1)
    changeSkill(unit,skillId,skillId,skillLv)
    --高星发个公告
    ShowNotice(unit,skillLv,skillIndex)
end

function i258_StarRandom(worker,unit)
    local player = GetOwningPlayer(unit)
    if(player ~= GetOwningPlayer(worker)) then
        --无法给别人用
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该物品无法对非自己的英雄使用|r")
        returnItem('i260',worker)
        return
    end
    --local skillId = GetSkillId(unit)
    local skillIndex = GetSkillIndex(unit)
    if(skillIndex == 0) 
    then
        --提示下，未拥有等级压制技能
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该英雄未拥有高级形态的等级压制|r")
        returnItem('i260',worker)
        return
    end
    local skillId = RandomSkill_List[skillIndex][1]

   -- DisplayTextToPlayer(player, 0, 0, skillId)

    if(skillId == "P200") 
    then
        --提示下，初始的无法随机
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621初级等级压制无法升星|r")
        returnItem('i260',worker)
        return
    end
    local skillLv = GetSkillLv()
    changeSkill(unit,skillId,skillId,skillLv)
    --随机到高星级公告一下
    ShowNotice(unit,skillLv,skillIndex)
end

--限定升星石使用次数
local i258_Star10_UseNum = {}

function i258_Star10(worker,unit)
    local player = GetOwningPlayer(unit)
    local playerIndex = GetPlayerId(player) + 1
    local skillIndex = GetSkillIndex(unit)
    local skillLv = 10

    --只允许使用一次
    if nil == i258_Star10_UseNum[playerIndex] then
        i258_Star10_UseNum[playerIndex] = 0
    end
    if 0 < i258_Star10_UseNum[playerIndex] then
        DisplayTimedTextToPlayer(player, 0, 0, 5, "|cffffcc00您已经使用过一次了|r" )
        returnItem('i286',worker)
        return
    end

    --无法给别人用
    if(player ~= GetOwningPlayer(worker)) then
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该物品无法对非自己的英雄使用|r")
        returnItem('i286',worker)
        return
    end
    
    --未拥有等级压制技能
    if skillIndex == 0 then
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该英雄未拥有高级形态的等级压制|r")
        returnItem('i286',worker)
        return
    end
    
    local skillId = RandomSkill_List[skillIndex][1]
    --满级无法升星
    if 10 == GetUnitAbilityLevel(unit, GetId(skillId)) then
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该技能星级已满|r")
        returnItem('i286',worker)
        return
    end

    --初始的无法随机
    if skillId == "P200" then
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621初级等级压制无法升星|r")
        returnItem('i286',worker)
        return
    end
    
    changeSkill(unit,skillId,skillId,skillLv)
    --高星级公告一下
    ShowNotice(unit,skillLv,skillIndex)
    i258_Star10_UseNum[playerIndex] = i258_Star10_UseNum[playerIndex] + 1
end

--等级压制-破灭之力
function i258_P209(unit)
    local skillLv = GetUnitAbilityLevel(unit, GetId("P209"))
    local rate = 1
    if(skillLv == 10)
    then
        rate = 1.4
    elseif(skillLv == 9)
    then
        rate = 1.34
    elseif(skillLv == 8)
    then
        rate = 1.28
    elseif(skillLv == 7)
    then
        rate = 1.24
    elseif(skillLv == 6)
    then
        rate = 1.20
    elseif(skillLv == 5)
    then
        rate = 1.18
    elseif(skillLv == 4)
    then
        rate = 1.16
    elseif(skillLv == 3)
    then
        rate = 1.14
    elseif(skillLv == 2)
    then
        rate = 1.12
    elseif(skillLv == 1)
    then
        rate = 1.1
    end

    return rate
end

--等级压制-死亡之力
function i258_P210(unit)
    local skillLv = GetUnitAbilityLevel(unit, GetId("P210"))
    local rate = 1
    if(skillLv == 10)
    then
        rate = 1.4
    elseif(skillLv == 9)
    then
        rate = 1.34
    elseif(skillLv == 8)
    then
        rate = 1.28
    elseif(skillLv == 7)
    then
        rate = 1.24
    elseif(skillLv == 6)
    then
        rate = 1.20
    elseif(skillLv == 5)
    then
        rate = 1.18
    elseif(skillLv == 4)
    then
        rate = 1.16
    elseif(skillLv == 3)
    then
        rate = 1.14
    elseif(skillLv == 2)
    then
        rate = 1.12
    elseif(skillLv == 1)
    then
        rate = 1.1
    end

    return rate
end

--等级压制-神秘之力
function i258_P211(unit)
    local skillLv = GetUnitAbilityLevel(unit, GetId("P211"))
    local rate = 1
    if(skillLv == 10)
    then
        rate = 1.4
    elseif(skillLv == 9)
    then
        rate = 1.34
    elseif(skillLv == 8)
    then
        rate = 1.28
    elseif(skillLv == 7)
    then
        rate = 1.24
    elseif(skillLv == 6)
    then
        rate = 1.20
    elseif(skillLv == 5)
    then
        rate = 1.18
    elseif(skillLv == 4)
    then
        rate = 1.16
    elseif(skillLv == 3)
    then
        rate = 1.14
    elseif(skillLv == 2)
    then
        rate = 1.12
    elseif(skillLv == 1)
    then
        rate = 1.1
    end

    return rate
end

--等级压制-觉醒之力
function i258_P212(unit)
    local skillLv = GetUnitAbilityLevel(unit, GetId("P212"))
    local rate = 1
    if(skillLv == 10)
    then
        rate = 1.3
    elseif(skillLv == 9)
    then
        rate = 1.24
    elseif(skillLv == 8)
    then
        rate = 1.19
    elseif(skillLv == 7)
    then
        rate = 1.17
    elseif(skillLv == 6)
    then
        rate = 1.15
    elseif(skillLv == 5)
    then
        rate = 1.14
    elseif(skillLv == 4)
    then
        rate = 1.13
    elseif(skillLv == 3)
    then
        rate = 1.12
    elseif(skillLv == 2)
    then
        rate = 1.11
    elseif(skillLv == 1)
    then
        rate = 1.1
    end

    return rate
end

--等级压制-梦魇
function i258_P218(defUnit)
    local rate = 1
    if(0 < GetUnitAbilityLevel(defUnit, GetId('B125'))) then
        rate = 1.2
    elseif(0 < GetUnitAbilityLevel(defUnit, GetId('B124'))) then
        rate = 1.18
    elseif(0 < GetUnitAbilityLevel(defUnit, GetId('B123'))) then
        rate = 1.16
    elseif(0 < GetUnitAbilityLevel(defUnit, GetId('B122'))) then
        rate = 1.14
    elseif(0 < GetUnitAbilityLevel(defUnit, GetId('B121'))) then
        rate = 1.12
    end
    --DisplayTextToForce(GetPlayersAll(), rate)
    return rate
end

--P205-P217的某些技能的临时加减
local function GetAddSkillId(skillId)
    local addSkillId
    if(skillId == "P205")
    then
        addSkillId = "T125"
    end

    if(skillId == "P206")
    then
        addSkillId = "T126"
    end

    if(skillId == "P207" or skillId == "P217")
    then
        addSkillId = "T127"
    end

    if(skillId == "P208")
    then
        addSkillId = "T128"
    end
    return addSkillId
end

function i258_P205_8_AddSkill(unit,skillId)
    local addSkillId = GetAddSkillId(skillId)
    local addSkillLv = GetUnitAbilityLevel(unit, GetId(skillId))

    UnitRemoveAbility( unit, GetId(addSkillId))
    UnitAddAbility(unit,GetId(addSkillId))
    UnitMakeAbilityPermanent( unit, true, GetId(addSkillId) )
    SetUnitAbilityLevel(unit, GetId(addSkillId),addSkillLv)
end

--等级压制
function i258_P205_8_RemoveSkill(unit,skillId)
    local removeSkillId = GetAddSkillId(skillId)

    UnitRemoveAbility( unit, GetId(removeSkillId))
end

-------------------------抽奖商抽出来的指定天赋书-----------------------------

local Luck_Arr = {
  [GetId('I401')] = {"i731", 1},
  [GetId('I402')] = {"i732", 2},
  [GetId('I403')] = {"i733", 3},
  [GetId('I404')] = {"i734", 4},
  [GetId('I405')] = {"i735", 5},
  [GetId('I406')] = {"i736", 6},
  [GetId('I407')] = {"i737", 7},
  [GetId('I408')] = {"i738", 8},
  [GetId('I409')] = {"i739", 9},
  [GetId('I410')] = {"i740", 10},
  [GetId('I411')] = {"i741", 11},
  [GetId('I412')] = {"i742", 12},
  --[GetId('I413')] = {"i743", 13},
  [GetId('I414')] = {"i744", 13},
  [GetId('I415')] = {"i745", 14},
 -- [GetId('I416')] = {"i746", 16},
  [GetId('I417')] = {"i747", 15},
  [GetId('I418')] = {"i748", 16},
  [GetId('I419')] = {"i749", 17},
  [GetId('I420')] = {"i750", 18},
  [GetId('I421')] = {"i751", 19},
  [GetId('I422')] = {"i752", 20},
}

function i258_LuckShop_Book(worker,unit, input_skillID)
    local player = GetOwningPlayer(unit)
    local old_SkillId = GetSkillId(unit)

    if(player ~= GetOwningPlayer(worker)) then
        --无法给别人用
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该物品无法对非自己的英雄使用|r")
        returnItem(Luck_Arr[input_skillID][1], worker)
        return
    end

    if(old_SkillId == 0) then
        --提示下，未拥有等级压制技能
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该英雄未拥有技能-等级压制|r")
        returnItem(Luck_Arr[input_skillID][1], worker)
        return
    end
    --固定1级
    local skillLv = 1
    --固定个技能编号
    local skillIndex = Luck_Arr[input_skillID][2]
    local skillId = RandomSkill_List[skillIndex][1]
    changeSkill(unit,old_SkillId,skillId,skillLv)
    --高星发个公告
    ShowNotice(unit,skillLv,skillIndex)
    local content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "的英雄".."|cffffffff，获得|r"..StarColor[skillLv].."技能|cffffcc00指定等级压制 - "..RandomSkill_List[skillIndex][2].."|r"
    DisplayTextToAll(content, 5)
end




-------------------------抽奖商抽出来的指定天赋书-----------------------------