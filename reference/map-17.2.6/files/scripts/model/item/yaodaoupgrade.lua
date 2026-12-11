local japi = require "jass.japi"

--村正妖刀升级形态的的逻辑
function CunZheng_Action()
    local damage = japi.GetEventDamage(0)
    japi.EXSetEventDamage(damage * 1.3)
end

function CunZheng_Skill(attacker, defUnit)
    local atkMax = GetUnitState(attacker, ConvertUnitState(0x15))
    local atkMin = GetUnitState(attacker, ConvertUnitState(0x14))
    local maxHP = GetUnitState(attacker, UNIT_STATE_MAX_LIFE)
    local damage = (atkMax + atkMin) * 2.3 + 0.3 * maxHP
    if(0 >= damage) then
        return
    end
    local effLoc = GetUnitLoc(defUnit)
    if(0 < GetUnitAbilityLevel(attacker, GetId('B060')) and false == Has_A_Item(attacker))
    then
        damage = A163_Debuff_Dur(attacker,damage)
    end
    -- DisplayTextToForce(GetPlayersAll(), "A163_Dur"..  damage)
    SetPhyDamagePoint( attacker,0,460,GetLocationX(effLoc),GetLocationY(effLoc),damage ) 
    if(true == TxShow) then
        CreateEffAtLoc("Cleave_Cast_Base_Purple.mdx", effLoc, 0.5, 3.6)
    end
end

function CunZheng_Get_probability( )
    return GetRandomInt(0, 100) < 20
end

--竹光妖刀升级形态的逻辑
function ZhuGuang_Action()
    local damage = japi.GetEventDamage(0)
    japi.EXSetEventDamage(damage * 1.4)
end

function ZhuGuang_Skill()
    local unit = GetTriggerUnit()
    local mana = GetUnitState(unit, UNIT_STATE_MANA) * 0.9
    if(0 >= mana) then
        return
    end
    SetMagicDamagePoint( unit,0,900,GetUnitX(unit),GetUnitY(unit),mana )
    if(true == TxShow) then
        CreateEffAtLoc("Frost_Nova_1.mdx", GetUnitLoc(unit), 0.5, 2)
    end
end

function ZhuGuang_Get_probability(  )
    return GetRandomInt(0, 100) < 50
end

--竹光-万象
local WX_Timer = {}  
local Unit_Arr = {}
local function i353_Timer_CD()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, WX_Timer)
    DestroyTimer(timer)
    WX_Timer[index] = nil
end

local function i353_Timer_End()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, WX_Timer)
    local unit = Unit_Arr[index]
    if nil ~= unit then
        UnitRemoveAbility( unit, GetId('T570'))
    end
    DestroyTimer(timer)
    WX_Timer[index] = nil
    Unit_Arr[index] = nil 
end

function i353_Action()
    local damage = japi.GetEventDamage(0)
    japi.EXSetEventDamage(damage * 1.24)
end

--万象状态启动加伤害、cd中弹出、普攻1层、技能3层、装备CD弹出 (下标代表层数、注意叠加属性的问题)
function i353_WX_Eff(unit,item)
    local flag = 3
    if 0 ~= japi.EXGetEventDamageData(2) then
        flag = 1
    end

    if 0 < GetUnitAbilityLevel(unit, GetId('T570')) then
        if flag ~= 1 then
            i353_Action()
        end
        return
    end
    --转一下CD，没到CD就不往下了
    local cd = japi.EXGetAbilityState(japi.EXGetUnitAbility(unit, GetId('I315')), 1)
    if cd > 0 then
        return
    end

    local index = GetUnitUserData(unit)
    local timer = WX_Timer[index]
    --冷却中也不往下了
    if nil ~= timer then
        return
    end
    timer = CreateTimer()
    local tarCount = GetItemCharges(item) + flag
    --启动万象了
    if tarCount >= 20 then
        TimerStart(timer, 5, false, i353_Timer_End)
        SetItemCharges(item, 0)
        UnitAddAbility(unit, GetId("T570"))
        japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('I315')), 1, 10)
    else
        SetItemCharges(item, tarCount)
        TimerStart(timer, 0.2, false, i353_Timer_CD)
    end
    WX_Timer[index] = timer
    Unit_Arr[index] = unit
end

--鬼切妖刀升级形态的逻辑
function GuiQie_Action1(realAtker, defUnit)
    if(nil == defUnit) then
        return
    end
    local damage = japi.GetEventDamage(0)
    damage = damage * 1.2
    japi.EXSetEventDamage(damage)
    SetRealDamage(realAtker, defUnit, damage * 0.18)
end

function GuiQie_Action2(defUnit)
    if(nil == defUnit) then
        return
    end
    local damage = japi.GetEventDamage(0)
    damage = damage * 1.2
    if(20 < GetRandomInt(0, 100)) then
        japi.EXSetEventDamage(damage)
        return
    end
    japi.EXSetEventDamage(damage * 2.3)
    if(true == TxShow)then
        --CreateEffByUnit("AZ_JianCi.mdx", defUnit,"origin", 1, 1)
        CreateEffByUnit("T338.mdx", defUnit,"origin", 1, 1)
    end
end

--破灭
function i350_Action(defUnit)
    local Max_life = GetUnitState(defUnit, UNIT_STATE_MAX_LIFE)
    local Cur_life = GetUnitState(defUnit, UNIT_STATE_LIFE)
    if Max_life * 0.4 > Cur_life then return end
    local defunit_id = GetUnitTypeId(defUnit)
    if GetId("m999") ~= defunit_id and GetId("m998") ~= defunit_id then
        local damage = japi.GetEventDamage(0)
        japi.EXSetEventDamage(damage * 1.3)
    end
end
--无我
local i351_timer = {}
local i351_DefUnit = {}
local i351_Num = {}

local function i351_End(index)
    if nil ~= i351_timer[index] then
        DestroyTimer(i351_timer[index])
    end
    local DefUnit = i351_DefUnit[index]
    local num = i351_Num[index]
    if nil ~= DefUnit and nil ~= num and 0 < GetUnitState(DefUnit, UNIT_STATE_LIFE) then
        SetUnitState( DefUnit, ConvertUnitState(0x20), GetUnitState(DefUnit, ConvertUnitState(0x20)) + num )
    end

    i351_timer[index] = nil
    i351_DefUnit[index] = nil
    i351_Num[index] = nil
end

local function i351_over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i351_timer)
    i351_End(index)

end

function i351_Action(attacker, defUnit)
    if -1 ~= IsInTable(defUnit, i351_DefUnit) then
        return
    end
    local index = AddArrAny(i351_DefUnit, defUnit)

    local Armor = GetUnitState(defUnit, ConvertUnitState(0x20))
    local num = Armor * 0.2 + 80
    --if(Armor - num  > 0)then
        SetUnitState( defUnit, ConvertUnitState(0x20), Armor - num )

        local timer = CreateTimer()
        TimerStart(timer, 5, false, i351_over)
        i351_timer[index] = timer
        --i351_DefUnit[index] = defUnit
        i351_Num[index] = num
    --end

end

local Unit_Num = {}

--鬼切妖刀
function i354_Action(unit)
    local index = IsInTable(unit, Tower_ALL)
    if nil ~= Unit_Num[index] then return end
    Unit_Num[index] =  3
    if not IsWorker(unit) then
        UnitAddAbility(unit, GetId("T572"))
    end
end

function i354_Atk(attacker, defUnit)
    local index = IsInTable(attacker, Tower_ALL)
    if nil == Unit_Num[index] or 0 > Unit_Num[index] then  return end
    Unit_Num[index] = Unit_Num[index] - 1

    local agi = GetHeroAgi(attacker,true)
    if nil ~= agi then
        SetRealDamage(attacker, defUnit, agi * 10)
    end
    if 0 == Unit_Num[index] then
        Unit_Num[index] = nil
        UnitRemoveAbility( attacker, GetId('T572'))
    end
end

function i355_Action(attacker)
    if 20 <= GetRandomInt(1, 100) then
        return
    end
    local level = 1
    if(IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER)) then
        level = 1
    else
        level = 2
    end
    local point = GetUnitLoc(attacker)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(attacker), point, 0, 'T571', level, 1,"q110" )
    SetUnitUserData(temp, GetUnitUserData(attacker))
    IssuePointOrderLoc( temp, "attack", Location(0, 0) )
end

function i355_damage(unit, defUnit)
    if nil == unit or nil == defUnit then return end
    local index = GetUnitUserData(unit)
    local realAtker = Tower_ALL[index]
    local damage = GetUnitState(realAtker, ConvertUnitState(0x12)) + GetUnitState(realAtker, ConvertUnitState(0x13))
    SetRealDamage( realAtker, defUnit,damage)
end


function i356_ATK(attacker, defUnit, item)
    local index = GetUnitUserData(attacker)
    local tarCount = GetItemCharges(item) + 1
    local unit_loc = GetUnitLoc(attacker)
    if 20 <= GetItemCharges(item) then
        SetItemCharges(item, 0)
        local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(attacker), unit_loc, 0, 'T714', 1, 2, 'q112' )
        SetUnitUserData(temp, index)
        local skillLoc = SomeSkillChooseLoc(unit_loc, GetUnitLoc(defUnit))
        IssuePointOrderLoc( temp, "carrionswarm", skillLoc)
        return
    end
    SetItemCharges(item, tarCount)
end

function i356_Damage(attacker, defUnit)
    if nil == attacker or nil == defUnit then return end
    local index = GetUnitUserData(attacker)
    local realAtker = Tower_ALL[index]
    local damage = GetHeroAgi(realAtker,true) * 25
    SetRealDamage( realAtker, defUnit, damage )
end
