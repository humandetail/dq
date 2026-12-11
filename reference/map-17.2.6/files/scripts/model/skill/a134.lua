local japi = require "jass.japi"
local A134_Loop_timers = {}
local A134_LoopNum = {}
local A134_Defunit = {}
local A134_Loc_Eff = {}
local A134_Defunit_Eff ={}
local A134_Unit_Eff = {}
--持续时间 和 检测一次的时间
local A134_During_Time = 5
local A134_Once_Time = 0.5
function A134_Action(unit,defUnit)
    --敌方英雄单位
    local point = GetUnitLoc(defUnit)
    local index = IsInTable(unit, Tower_ALL)
    local Ltimer = A134_Loop_timers[index]
    --如果决斗别人马上结束当前决斗
    if(Ltimer ~= nil) then
        A134_End(index)
    end
        --创建马甲给双方单位添加禁言 
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T143', 1, 1 )
    SetUnitUserData(temp, index)
    IssueTargetOrder( temp, "thunderbolt", defUnit)
    --决斗特效
    
    if(GetUnitTypeId(unit) == GetId('G062')) then
        A134_Loc_Eff[index] = CreateEffAtLoc("JueDouing.mdx", point, 5, 1)
    end
    A134_Defunit_Eff[index] = CreateEffByUnit("JueDou.mdx", defUnit, "overhead", 4,2)
    A134_Unit_Eff[index] = CreateEffByUnit("JueDou.mdx", unit, "overhead", 4,2)
    Ltimer = CreateTimer()
    TimerStart(Ltimer, A134_Once_Time, true, A134_Loop)
    A134_Loop_timers[index] = Ltimer
    A134_LoopNum[index] = 0
    A134_Defunit[index] = defUnit
end

-- 决斗加攻击
function A134_Loop()
    local Ltimer = GetExpiredTimer()
    local index = IsInTable(Ltimer, A134_Loop_timers)
    local defUnit = A134_Defunit[index]
    local unit = Tower_ALL[index]
    local SkillId = "T149"
    local OldSkillId = "T149"
    local SkillLv = 0
    --被决斗的单位是否死亡
    if (nil ~= defUnit and 0 >= GetUnitState(defUnit, UNIT_STATE_LIFE)) then
        --决斗增加攻击的技能
        if ( 0 < GetUnitAbilityLevel(unit, GetId('T149')))then
            OldSkillId = "T149"
            SkillId = "T149"
            SkillLv = GetUnitAbilityLevel(unit, GetId('T149'))
        elseif( 0 < GetUnitAbilityLevel(unit, GetId('T150')))then
            OldSkillId = 'T150'
            SkillId = "T150"
            SkillLv = GetUnitAbilityLevel(unit, GetId('T150'))
        elseif(0 <  GetUnitAbilityLevel(unit, GetId('T151')))then
            OldSkillId = 'T151'
            SkillId = "T151"
            SkillLv = GetUnitAbilityLevel(unit, GetId('T151'))
        elseif(0 <  GetUnitAbilityLevel(unit, GetId('T152')))then
            OldSkillId = 'T152'
            SkillId = "T152"
            SkillLv = GetUnitAbilityLevel(unit, GetId('T152'))
        elseif(0 < GetUnitAbilityLevel(unit, GetId('T153')))then
            OldSkillId = 'T153'
            SkillId = "T153"
            SkillLv = GetUnitAbilityLevel(unit, GetId('T153'))
        end

        local value = 1
        --A杖增加的攻击变成200
        if(Has_A_Item(unit))then
            value = 2
        end
        SkillLv = SkillLv + value

        if(SkillId == "T149" and SkillLv > 30)then 
            SkillId = "T150"
            SkillLv = SkillLv - 30
        elseif(SkillId == "T150" and SkillLv > 30)then 
            SkillId = "T151"
            SkillLv = SkillLv - 30
        elseif(SkillId == "T151" and SkillLv > 30)then 
            SkillId = "T152"
            SkillLv = SkillLv - 30
        elseif(SkillId == "T152" and SkillLv > 30)then 
            SkillId = "T153"
            SkillLv = SkillLv - 30
        end

        --还是做个保护
        if(SkillLv > 30) then
            SkillLv = 30
        end

        UnitRemoveAbility( unit, GetId(OldSkillId))
        UnitAddAbility(unit,GetId(SkillId))
        UnitMakeAbilityPermanent(unit, true, GetId(SkillId))
        SetUnitAbilityLevel(unit, GetId(SkillId),SkillLv)

        
        --DisplayTextToForce(GetPlayersAll(), "SkillId " .. SkillId)
        --DisplayTextToForce(GetPlayersAll(), "OldSkillId " .. OldSkillId)
        CreateEffAtLoc("JueDouShengLiOverHead.mdx", GetUnitLoc(unit), 1, 1)
        A134_End(index)
        return
    end

    A134_LoopNum[index] = A134_LoopNum[index] + 1
    if(A134_LoopNum[index] == A134_During_Time / A134_Once_Time) then
        --决斗失败返还cd
        if(nil ~= unit) then
            local skillCD = japi.EXGetAbilityDataReal(japi.EXGetUnitAbility(unit, GetId('A134')), 1, 105)
            japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('A134')), 1, skillCD/2)
        end
        A134_End(index)
    end
end
-- 封装决斗结束清除逻辑
function A134_End(index)
    if(nil ~= A134_Loop_timers[index]) then
        DestroyTimer(A134_Loop_timers[index])
    end
    if(nil ~= A134_Defunit_Eff[index]) then
        DestroyEffect(A134_Defunit_Eff[index])
    end
    if(nil ~= A134_Unit_Eff[index]) then
        DestroyEffect(A134_Unit_Eff[index])
    end
    if(nil ~= A134_Loc_Eff[index]) then
        DestroyEffect(A134_Loc_Eff[index])
    end
    A134_Loop_timers[index] = nil
    A134_LoopNum[index] = nil
    A134_Defunit[index] = nil
    A134_Defunit_Eff[index] = nil
    A134_Unit_Eff[index] = nil
    A134_Loc_Eff[index] = nil
end
