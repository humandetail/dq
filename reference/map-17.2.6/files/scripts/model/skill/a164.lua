A164_Timers = {}
local A164_GetSkill = {}
local A164_DefUnitLv = {}
local japi = require "jass.japi"
local effName

--和等级相关的140吞噬所得金币
local rateGold = 140

function A164_study(skillUnit)
    local skillLv = GetUnitAbilityLevel(skillUnit, GetId('A164'))
    if 1 == skillLv then
        UnitAddAbility(skillUnit,GetId('T329'))
        UnitMakeAbilityPermanent( skillUnit, true, GetId('T329') )
    else
        SetUnitAbilityLevel(skillUnit, GetId('T329'),skillLv)
    end
end

function A164_ability(unit,defUnit)
    local player = GetOwningPlayer(unit)
    local index = IsInTable(unit, Tower_ALL)
    local timer = A164_Timers[index]
    local gold
    local skillLv = GetUnitAbilityLevel(unit, GetId('T329'))
    local monsterID = ""
    local skillID = ""
    local flagLv = 0
    for i, v in pairs(Monster_Skill_Arr) do
        monsterID = v[1]
        skillID = v[2]
        if(GetUnitTypeId(defUnit) == GetId(monsterID) and "" ~= skillID) then

            --透支点大于13的doom有可能吃到更好的技能
            if("" ~= v[3] and nil ~= v[3] and J100_TouZhiDian_Arr[GetPlayerId(player) + 1] > 13 ) then
                skillID = v[3]
            end

            if(A164_GetSkill[index] ~= "" and A164_GetSkill[index] ~= nil) then
                flagLv = GetUnitAbilityLevel(unit, GetId(skillID))
                UnitRemoveAbility( unit, GetId(A164_GetSkill[index]))
            end
            --一样的技能就升级
            if(A164_GetSkill[index] == skillID) then
                if(flagLv < 5) then
                    flagLv = flagLv + 1
                end
            elseif(0 == flagLv) then
                --重新随机等级
                flagLv = GetRandomInt(4, 5)
            end
            A164_GetSkill[index] = skillID
            UnitAddAbility(unit,GetId(skillID))
            UnitMakeAbilityPermanent( unit, true, GetId(skillID) )
            SetUnitAbilityLevel(unit, GetId(skillID),flagLv)
            break
        else
        end
    end
    if 0 == flagLv then
        UnitRemoveAbility(unit, GetId('T329'))
        UnitAddAbility(unit,GetId('T329'))
        UnitMakeAbilityPermanent( unit, true, GetId('T329') )
        SetUnitAbilityLevel(unit, GetId('T329'),skillLv) 
    end
end

--返回冷却
local A164_TimerCD = {}
local function A164_timerCD_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A164_TimerCD)
    local unit = Tower_ALL[index]
    --UnitResetCooldown(unit)
    japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('A164')), 1, 0)
    DestroyTimer(timer)
    A164_TimerCD[index] = nil
end

function A164_Action(unit,defUnit)
    local player = GetOwningPlayer(unit)
    local index = IsInTable(unit, Tower_ALL)
    local timer = A164_Timers[index]
    local gold
    local skillLv = GetUnitAbilityLevel(unit, GetId('A164'))
    
    if(timer ~= nil) then
        DisplayTextToPlayer(player, 0, 0, "|cffEE0000吞噬的单位尚未消化完毕|r")
        --japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('A164')), 1, 0)
        local timerCD = CreateTimer()
        TimerStart(timerCD, 0.1, false, A164_timerCD_end)
        A164_TimerCD[index] = timerCD
        return
    end

    --对BOSS单位无效，但是会立即返回金钱 并且释放一个等级炮
    if(UnitIsHero(defUnit)) then
        local defUnitLv = GetUnitLevel(defUnit)
        local damage = defUnitLv * 200
        gold = defUnitLv * rateGold
        --吞噬所得的金币统计
        UpDate_GetGold_Arr(GetPlayerId(player),"吞噬",GetUnitName(unit),gold)
        SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + gold)
        CreateTextByUnit("+ " .. gold, 0.025, unit, 1, 255, 204, 0)
        --回蓝
        SetUnitState( unit, UNIT_STATE_MANA,GetUnitState(unit, UNIT_STATE_MANA) + GetUnitState(unit, UNIT_STATE_MAX_MANA)/2)
    
        if(2 == Game_Mode or IsShopBoss(defUnit) or GetUnitTypeId(defUnit) == GetId('mBOS')) then
            damage = damage + GetUnitState(defUnit, UNIT_STATE_LIFE) * 0.1
        else
            damage = damage + GetUnitState(defUnit, UNIT_STATE_LIFE) * 0.3
        end
        SetRealDamage(unit,defUnit,damage)
        effName = "Abilities\\Spells\\Human\\MarkOfChaos\\MarkOfChaosDone.mdl"
        if(true == TxShow and GetUnitTypeId(unit) == GetId('G061')) then
            effName = "GaoDa_TunShi.mdx"
        end
        CreateEffByUnit(effName, defUnit, "chest", 1)
        return
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('G061')) then
        CreateEffAtLoc("GaoDa_TunShi.mdx", GetUnitLoc(defUnit), 1, 1)
    end

    timer = CreateTimer()
    --暂定每秒消化3%的生命值和200*Lv
    local time = math.ceil(GetUnitState(defUnit, UNIT_STATE_LIFE) / ( 200 * skillLv + GetUnitState( defUnit,UNIT_STATE_MAX_LIFE ) * 0.03))

    --DisplayTextToForce(GetPlayersAll(), time)
    A164_Timers[index] = timer
    A164_DefUnitLv[index] = GetUnitLevel(defUnit)
    TimerStart(timer, time, false, A164_time_over)
    --回蓝
    SetUnitState( unit, UNIT_STATE_MANA,GetUnitState(unit, UNIT_STATE_MANA) + GetUnitState(unit, UNIT_STATE_MAX_MANA)/2)
    UnitKillUnit(unit, defUnit)
    
end

function A164_time_over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A164_Timers)
    local unit = Tower_ALL[index]
    local level = A164_DefUnitLv[index]
    local gold = level * rateGold
    local player = GetOwningPlayer(unit)
    --KillUnit(defUnit)
    CreateTextByUnit("+ " .. gold, 0.025, unit, 1, 255, 204, 0)
    --吞噬所得的金币统计
    UpDate_GetGold_Arr(GetPlayerId(player),"吞噬",GetUnitName(unit),gold)
    SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(GetOwningPlayer(unit), PLAYER_STATE_RESOURCE_GOLD) + gold)
    A164_Timers[index] = nil
    A164_DefUnitLv[index] = nil
end

--接下来是末日使者可以从敌人身上获取的某些技能 持续更新
--查克拉魔法  
A164_T300_Auto_DefUnit = {}
function A164_T300_Action(unit,defUnit) 
    if IsBOX(defUnit) or IsWorker(defUnit) then
        return
    end
    A164_T300_Auto_DefUnit[IsInTable(unit, Tower_ALL)] = defUnit
    local skillLv = GetUnitAbilityLevel(unit, GetId('T300'))
    local addMANA 
    if(skillLv == 5) then
        addMANA = GetUnitState(unit, UNIT_STATE_MAX_MANA) * 0.15 + 700
    elseif(skillLv == 4) then
        addMANA = GetUnitState(unit, UNIT_STATE_MAX_MANA) * 0.1 + 600
    elseif(skillLv == 3) then
        addMANA = GetUnitState(unit, UNIT_STATE_MAX_MANA) * 0.05 + 500
    elseif(skillLv == 2) then
        addMANA = 400
    else
        addMANA = 300
    end
    CreateEffByUnit("Abilities\\Spells\\Items\\AIim\\AIimTarget.mdl", defUnit, "origin", 1)
    SetUnitState( defUnit, UNIT_STATE_MANA,GetUnitState(defUnit, UNIT_STATE_MANA) + addMANA)
end

--狂战士的怒吼
function A164_T301_Action(skillUnit)
    local index = IsInTable(skillUnit, Tower_ALL)
    local level = GetUnitAbilityLevel(skillUnit, GetId('T301'))
    local point = GetUnitLoc(skillUnit)
    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)

    local unit
    local temp
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(skillUnit), point, 0, 'T174', level, 11 )
            SetUnitUserData(temp, index)
            IssueTargetOrder( temp, "shadowstrike", unit )
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    RemoveLocation(point)
end
--秘术异蛇
local A164_T302_Number = {}
local A164_T302_TargArr = {}
function A164_T302_Action(unit,defUnit)
    local Index = IsInTable(unit, Tower_ALL)
    A164_T302_Number[Index] = 1
    local point = GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T177', 1, 1,"q034" )
    SetUnitUserData(temp, Index)  
    IssueTargetOrder( temp, "thunderbolt", defUnit )
end
--秘术异蛇返回逻辑
local function A164_T302_return(unit,point,Index)
    local skillLv = GetUnitAbilityLevel(unit, GetId('T302'))
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T178', 1, 1)
    SetUnitUserData(temp, Index)  
    IssueTargetOrder( temp, "thunderbolt", unit )
    local addMANA = skillLv * 100 * A164_T302_Number[Index]
    SetUnitState( unit, UNIT_STATE_MANA,GetUnitState(unit, UNIT_STATE_MANA) + addMANA)
    A164_T302_Number[Index] = nil
    A164_T302_TargArr[Index] = nil
end

function A164_T302_Eff(unit,defUnit)
    japi.EXSetEventDamage(0)
    local skillLv = GetUnitAbilityLevel(unit, GetId('T302'))
    local point = GetUnitLoc(defUnit)
    local Index = IsInTable(unit, Tower_ALL)

    local targ_Arr = A164_T302_TargArr[Index]
    if(nil == targ_Arr) then
        targ_Arr = {}
    end
    AddArrAny(targ_Arr,defUnit)
    A164_T302_TargArr[Index] = targ_Arr

    local damage = skillLv * A164_T302_Number[Index] * 2000
    --被石化凝视的单位伤害加倍
    if(-1 ~= IsInTable(defUnit, A007_units)) then
        damage = damage * 2
    end
    SetMagicDamage( unit, defUnit, damage )

    A164_T302_Number[Index] = A164_T302_Number[Index] + 1
    if (A164_T302_Number[Index] > 7) then
        A164_T302_return(unit,point,Index)
        return
    end
    local unitTarg
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    for _ in _loop_() do
        unitTarg = FirstOfGroup(unitG)
        if (nil == unitTarg) then 
            A164_T302_return(unit,point,Index)
           -- DisplayTextToForce(GetPlayersAll(), "2222退出")
            break 
        end
        GroupRemoveUnit(unitG, unitTarg)
        --  GetUnitAbilityLevel(unitTarg, GetId('B090')) > 0 and   
        if(-1 == IsInTable(unitTarg, targ_Arr) and IsUnitOwnedByPlayer(unitTarg, Player(11)) and GetUnitState(unitTarg,UNIT_STATE_LIFE) > 0) then
            local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T177', 1, 1,"q034" )
            SetUnitUserData(temp, Index)  
            IssueTargetOrder( temp, "thunderbolt", unitTarg )
            break
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

--混乱之箭
function A164_T303_Action(unit,defUnit)
    local Index = IsInTable(unit, Tower_ALL)
    local point = GetUnitLoc(unit)
    local skillLv = GetUnitAbilityLevel(unit, GetId('T303'))
    local lv
    
    if(skillLv == 5) then
        lv = GetRandomInt(1, 6)
    elseif(skillLv == 4) then
        lv = GetRandomInt(1, 5)
    elseif(skillLv == 3) then
        lv = GetRandomInt(1, 4)
    elseif(skillLv == 2) then
        lv = GetRandomInt(1, 3)
    else
        lv = GetRandomInt(1, 2)
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T200', lv, 4,"q035" )
    SetUnitUserData(temp, Index)  
    IssueTargetOrder( temp, "thunderbolt", defUnit )
end

function A164_T303_Damage(realAtker,attacker,defUnit)
    japi.EXSetEventDamage(0)
    local skillLv = GetUnitAbilityLevel(realAtker, GetId('T303'))
    local lv = GetUnitAbilityLevel(attacker, GetId('T200'))
    local damage = skillLv * 2000 + 4000 - lv*2000
    if(damage > 0) then
        CreateTextTagByUnit(lv, 0.03, defUnit)
        SetMagicDamage( realAtker, defUnit, damage )
    end
end

function A164_T307(realAtker)
    local skillLv = GetUnitAbilityLevel(realAtker, GetId('T307'))
    local rate = 1 + 0.04 * skillLv
    return rate
end

--战争践踏
function A164_T310_Action()
    local unit = GetTriggerUnit()
    local HeroStr = GetHeroStr(unit, true)
    local level = HeroStr/200
    local point = GetUnitLoc(unit)
    if (level <= 1) then
        level = 1
    end
    if (level > 11) then
        level = 11
    end
    level = math.floor(level)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T109', level, 1 )
    IssueImmediateOrder( temp, "stomp" )
end
--嗜血渴望
function A164_T311_Action()
    local unit = GetTriggerUnit()
    local skillLv = GetUnitAbilityLevel(unit, GetId('T311'))
    local point = GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T110', skillLv, 0.5 )
    IssueTargetOrder( temp, "bloodlust", unit )
    -- DisplayTextToForce(GetPlayersAll(), "A163_Dur"..  A163_Dur)
end
--闪烁
local A164_T312_Timers = {}
local A164_T312_Loc = {}
local function A164_T312_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A164_T312_Timers)
    local skillTarLoc = A164_T312_Loc[index]
    local unit = Tower_ALL [index]
    DestroyTimer(timer)
    if(nil ~= unit)then
        SetUnitPositionLoc(unit, skillTarLoc)
    end
    A164_T312_Timers[index] = nil
    A164_T312_Loc[index] = nil
end
function A164_T312_Action(unit,skillTarLoc)
    local index = IsInTable(unit, Tower_ALL)
    local timer = CreateTimer()
    A164_T312_Timers[index] = timer
    A164_T312_Loc[index] = skillTarLoc
    TimerStart(timer, 0.1, false, A164_T312_Over)
end
--编织
local A164_T313_timer = {}
local A164_T313_Defunit = {}

local function A164_T313_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A164_T313_timer)
    local defUnit = A164_T313_Defunit[index]
    DestroyTimer(timer)
    if(nil ~= defUnit)then
        UnitRemoveAbility( defUnit, GetId("T124"))
    end
    A164_T313_timer[index] = nil
    A164_T313_Defunit[index] = nil
end

function A164_T313_Action(skillTarLoc)
    local unit = GetTriggerUnit()
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local skillLv = GetUnitAbilityLevel(unit, GetId('T313'))
    local unitG = CreateGroup()
    local defUnit
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and GetUnitState(defUnit, UNIT_STATE_LIFE) > 0 ) then
            UnitRemoveAbility( defUnit, GetId("T124"))
            UnitAddAbility(defUnit,GetId("T124"))
            UnitMakeAbilityPermanent( defUnit, true, GetId("T124"))
            SetUnitAbilityLevel(defUnit, GetId("T124"),skillLv)
            CreateEffByUnit("Abilities\\Weapons\\AvengerMissile\\AvengerMissile.mdl", defUnit, "chest", 5)
            local timer = CreateTimer()
            TimerStart(timer, 5, false, A164_T313_Over)
            local index = AddArrAny(A164_T313_timer, timer)
            A164_T313_Defunit[index] = defUnit
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)  
end

--阎刃
local T314_Timer = {}
local T314_unit = {}
local T314_defunit = {}
local T314_time = {}
local time = 0
local function A164_T314_Over(index)
    if(nil ~= T314_Timer[index]) then
        DestroyTimer(T314_Timer[index])
    end
    T314_time[index] = nil
    T314_Timer[index] = nil
    T314_unit[index] = nil
    T314_defunit[index] = nil
    -- DisplayTextToForce(GetPlayersAll(), "end  ")
end
local function A164_T314_Timer()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, T314_Timer)
    local unit = T314_unit[index]
    local defUnit = T314_defunit[index]
    local skillLv = GetUnitAbilityLevel(unit, GetId('T314'))
    local damage = GetUnitState(defUnit,UNIT_STATE_LIFE) * 0.01 * skillLv
    --BOSS效果减半
    if(2 == Game_Mode or IsShopBoss(defUnit) or GetUnitTypeId(defUnit) == GetId('mBOS')) then
        damage = damage * 0.5
    end
    -- DisplayTextToForce(GetPlayersAll(), "T314_time[index]  "..  T314_time[index])
    if(IsUnitOwnedByPlayer(defUnit, Player(11)) and GetUnitState(defUnit,UNIT_STATE_LIFE) > 0) then
        SetMagicDamage( unit, defUnit, damage )
    end
    if(nil ~= T314_time[index] )then
        T314_time[index] = T314_time[index] - 1
    end
    if (0 >= T314_time[index]) then
        A164_T314_Over(index)
    end
end
function A164_T314_Action(unit,defUnit)
    local index = IsInTable(unit, Tower_ALL)
    local timer = T314_Timer[index]
    if(nil ~= timer) then
        A164_T314_Over(index)
    end
    local skillLv = GetUnitAbilityLevel(unit, GetId('T314'))
    local damage = GetUnitState(defUnit,UNIT_STATE_LIFE) * 0.01 * skillLv
    --特殊BOSS效果减半
    if(2 == Game_Mode or IsShopBoss(defUnit) or GetUnitTypeId(defUnit) == GetId('mBOS')) then
        damage = damage * 0.5
    end
    if(IsUnitOwnedByPlayer(defUnit, Player(11)) and GetUnitState(defUnit,UNIT_STATE_LIFE) > 0) then
        local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(defUnit), 0, 'T139', 1, 1 ) 
        IssueTargetOrder( temp, "thunderbolt", defUnit )
        SetMagicDamage( unit, defUnit, damage )
        CreateEffByUnit("Abilities\\Spells\\Other\\SoulBurn\\SoulBurnbuff.mdl", defUnit, "head", 4)
    end
    timer = CreateTimer()
    time = 4
    T314_time[index] = time
    T314_unit[index] = unit
    T314_defunit[index] = defUnit
    TimerStart(timer, 1, true, A164_T314_Timer)
    T314_Timer[index] = timer
end
--压倒性优势
local japi = require "jass.japi"
function A164_T315_Action(skillTarLoc)
    local unit = GetTriggerUnit()
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local skillLv = GetUnitAbilityLevel(unit, GetId('T315'))
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 400, null)
    local i = 0
    for _ in _loop_() do
        local mon = FirstOfGroup(unitG)
        if (nil == mon) then break end
        GroupRemoveUnit(unitG, mon)
        if(IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE)) then 
            if(UnitIsHero(mon)) then
                i = i + 5
            else
                i = i + 1
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    --设置伤害
    local Damage =  i * skillLv * (GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))) * 0.2
    SetPhyDamagePoint( unit,0,500,loc_x,loc_y,Damage )
    if(true == TxShow) then
        local eff = CreateEffAtLoc("overwhelmingodds.mdx",skillTarLoc, 0.2,1.5)
        japi.EXSetEffectSpeed(eff,4)
    end
    -- DisplayTextToForce(GetPlayersAll(), "压倒性优势伤害为 " .. Damage)
end
--超强力量
function A164_T316_Action()
    local unit = GetAttacker()
    local index = IsInTable(unit, Tower_ALL)
    local point = GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T144', GetUnitAbilityLevel(unit, GetId('T316')), 0.5 )
    RemoveLocation(point)
    SetUnitUserData(temp, index)
    IssueTargetOrder( temp, "bloodlust", unit )
end

function A164_T316_Get_probability(unit)
    local level = GetUnitAbilityLevel(unit, GetId('T316'))
    if(1 == level)then
        return 6
    elseif(2 == level)then
        return 8
    elseif(3 == level)then
        return 10
    elseif(4 == level)then
        return 12
    elseif(5 == level)then
        return 14
    else
        return 0
    end
end
--邪恶祭祀
function A164_T317_Action(defUnit)
    local unit = GetTriggerUnit()
    local index = IsInTable(unit, Tower_ALL)
    local level = GetUnitAbilityLevel(unit, GetId('T317'))
    local flag = 0
    if(1 == level) then
        flag = 0.04
    elseif (2 == level) then
        flag = 0.06
    elseif (3 == level) then
        flag = 0.08
    elseif (4 == level) then
        flag = 0.10
    elseif (5 == level) then
        flag = 0.12
    end
    if(0 == flag) then
        return
    end
    local addMANA = flag * GetUnitState(defUnit, UNIT_STATE_MAX_LIFE)
    if(addMANA > 3000)then
        addMANA = 3000
    end
    if(addMANA < 200)then
        addMANA = 200
    end
    UnitKillUnit(unit, defUnit)
    CreateEffByUnit("Abilities\\Spells\\Items\\AIim\\AIimTarget.mdl", unit, "origin", 1)
    SetUnitState( unit, UNIT_STATE_MANA,GetUnitState(unit, UNIT_STATE_MANA) + addMANA)
end
--冰霜魔盾
local A164_T318_nowNumber = {}
local A164_T318_Timers = {}
local A164_T318_DefUnit = {}
A164_T318_Tar_DefUnit = {}
local function a164_T318_Damage(unit,tarUnit)
    local index = GetUnitUserData(unit)
    local position = GetUnitLoc(tarUnit)
    local loc_x = GetLocationX(position)
    local loc_y = GetLocationY(position)
    local unitG = CreateGroup()
    local level = GetUnitAbilityLevel(unit, GetId('T318'))
    local HeroInt = GetHeroInt(unit, true)
    local defUnit
    local damage
    local temp
    if(5 == level)then
        damage = 1500 + HeroInt * 2
    elseif(4 == level)then
        damage = 1200 + HeroInt * 2
    elseif(3 == level)then
        damage = 900 + HeroInt * 2
    elseif(2 == level)then
        damage = 600 + HeroInt * 2
    else
        damage = 300 + HeroInt * 2
    end
    if(Has_A_Item(unit)) then
        damage = damage + HeroInt * 2
    end
    local temp1 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), position, 0, 'T223', 1, 2,"q045")
    SetUnitUserData(temp1, index)
    SetMagicDamagePoint(temp1,0.2,800,loc_x,loc_y,damage)
    local temp2 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), position, 0, 'T224', 1, 2)
    SetUnitUserData(temp2, index)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defUnit, Player(11))) then
            IssueTargetOrder(temp2, "slow", defUnit)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)  
    if(true == TxShow) then
        CreateEffAtLoc("T1946.mdx", position, 1,0.5)
    end
end

local function a164_T318_Skill_Loop_End(time)
    local index = IsInTable(time, A164_T318_Timers)
    DestroyTimer(time)
    A164_T318_Timers[index] = nil
    A164_T318_DefUnit[index] = nil
    A164_T318_nowNumber[index] = nil
end

local function a164_T318_Skill_Loop()
    local time = GetExpiredTimer()
    local index = IsInTable(time, A164_T318_Timers)
    local unit = Tower_ALL[index]
    local defUnit = A164_T318_DefUnit[index]
    a164_T318_Damage(unit,defUnit)
    local Number = A164_T318_nowNumber[index]
    A164_T318_nowNumber[index] = Number + 1
    if (4 <= A164_T318_nowNumber[index]) then 
        a164_T318_Skill_Loop_End(time)
    end
end

function A164_T318_Action(unit,defUnit)
    local Number = 0
    local index = GetUnitUserData(unit)
    local time = A164_T318_Timers[index]
    local skillTarLoc = GetUnitLoc(unit)
    A164_T318_Tar_DefUnit[index] = defUnit
    if(nil ~= time) then
        a164_T318_Skill_Loop_End(time)
    end
    time = CreateTimer()
    if(true == TxShow) then
        CreateEffByUnit("Abilities\\Spells\\Undead\\FrostArmor\\FrostArmorTarget.mdl", defUnit, "chest",8)
    end
    a164_T318_Damage(unit,defUnit)
    TimerStart(time, 1.5, true, a164_T318_Skill_Loop)
    A164_T318_Timers[index] = time
    A164_T318_DefUnit[index] = defUnit
    A164_T318_nowNumber[index] = Number
end
--追踪术
local A164_T319_DefUnits = {}
local A164_T319_Timer = {} 
local A164_T319_SkillUnit = {}
local function A164_T319_End(timer)
    local index = IsInTable(timer, A164_T319_Timer)
    DestroyTimer(timer)
    A164_T319_SkillUnit[index] = nil
    A164_T319_DefUnits[index] = nil
    A164_T319_Timer[index] = nil
end

local function A164_T319_Time_Over( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A164_T319_Timer)
    A164_T319_End(timer)
end

function A164_T319_Action(unit,defUnit)
    local index = IsInTable(defUnit, A164_T319_DefUnits)
    if(index == -1)then
        index = AddArrUnit(A164_T319_DefUnits,defUnit)
    end
    local timer = A164_T319_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 10, false, A164_T319_Time_Over)
    if(true == TxShow) then
        CreateEffByUnit("Abilities\\Spells\\NightElf\\FaerieFire\\FaerieFireTarget.mdl", defUnit, "overhead", 10)
    end
    A164_T319_Timer[index] = timer
    A164_T319_SkillUnit[index] = unit
end

function A164_T319_AddMoney(unit,defUnit)
    if(nil == unit) then
        return
    end
    local index = IsInTable(defUnit, A164_T319_DefUnits)
    if(index == -1)then
        return
    end
    local skillUnit = A164_T319_SkillUnit[index]
    local level = GetUnitAbilityLevel(skillUnit, GetId('T319'))
    local timer = A164_T319_Timer[index]
    if(nil ~= timer) then
        A164_T319_End(timer)
    end
    --DisplayTextToForce(GetPlayersAll(), "打到钱了")
    local addMoney = 0
    if(0 == level) then
        return
    end
    if(1 == level) then
        addMoney = GetRandomInt(10,50)
    elseif(2 == level) then 
        addMoney = GetRandomInt(15,60)
    elseif(3 == level) then
        addMoney = GetRandomInt(20,70)
    elseif(4 == level) then
        addMoney = GetRandomInt(25,80)
    elseif(5 == level) then
        addMoney = GetRandomInt(30,90)
    end
    if (UnitIsHero(defUnit)) then
        addMoney = addMoney * 6
    end
    if (1 == Game_Mode) then
        addMoney = addMoney/2
    end
    addMoney = math.floor(addMoney)
    CreateTextByUnit("赏金+ " .. addMoney, 0.025, skillUnit, 1, 255, 204, 0)
    --追踪术所得的金币统计
    local player = GetOwningPlayer(skillUnit)
    UpDate_GetGold_Arr(GetPlayerId(player),"追踪术",GetUnitName(skillUnit),addMoney)
    SetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + addMoney)
end
--强化图腾
function A164_T322_Action(attacker)
    UnitRemoveAbility(attacker, GetId('B177'))
    UnitRemoveAbility(attacker, GetId('B222'))
end
--吸魂巫术
local A164_T323_Timer = {}
local A164_T323_Count = {}
local function A164_T323_Skill_End(index)
    local unit = Tower_ALL[index]
    local timer = A164_T323_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    local count = A164_T323_Count[index]
    if(nil ~= count and nil ~= unit) then
        local HeroInt = GetHeroInt(unit, false)
        SetHeroInt( unit, HeroInt - count, true )
    end
    A164_T323_Timer[index] = nil
    A164_T323_Count[index] = nil
end

local function A164_T323_Skill_Over(  )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A164_T323_Timer)
    A164_T323_Skill_End(index)
end

function A164_T323_Skill(skillTarLoc)
    local unit = GetTriggerUnit()
    local index = IsInTable(unit, Tower_ALL)
    local level = GetUnitAbilityLevel(unit, GetId('T323'))
    local point = GetUnitLoc(unit)

    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 300, null)
    local defUnit
    local temp
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, "T058", level, 6, 'q047' )
            SetUnitUserData(temp, index)
            IssueTargetOrder( temp, "drain", defUnit )
        end
    end
    if(nil ~= temp) then
        A164_T323_Skill_End(index)
        local timer = CreateTimer()
        TimerStart(timer, 8, false, A164_T323_Skill_Over)
        A164_T323_Timer[index] = timer
    end
    GroupClear(unitG)
    DestroyGroup(unitG) 
end

function A164_T323_Action(realAtker)
    local index = IsInTable(realAtker, Tower_ALL)
    local level = GetUnitAbilityLevel(realAtker, GetId('T323'))
    local addCount = 0
    if(1 == level) then
        addCount = 5
    elseif(2 == level) then
        addCount = 7
    elseif(3 == level) then
        addCount = 10
    elseif(4 == level) then
        addCount = 13
    elseif(5 == level) then
        addCount = 15
    end
    if(Has_A_Item(realAtker)) then
        addCount = addCount + 10
    end
    if(nil == A164_T323_Count[index]) then
        A164_T323_Count[index] = 0
    end
    -- 无尽下小兵减半下双倍
    if (1 == Game_Mode) then
        addCount = addCount * 2
    end
    local HeroInt = GetHeroInt(realAtker, false)
    SetHeroInt( realAtker, HeroInt + addCount, true )
    A164_T323_Count[index] = A164_T323_Count[index] + addCount
end
--鱼人碎击
function A164_T324_Action( )
    local skillUnit = GetTriggerUnit()
    local point = GetUnitLoc(skillUnit)
    local level = GetUnitAbilityLevel(skillUnit, GetId('T324'))
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(skillUnit), point, 0, 'T034', level, 1.0 )
    SetUnitUserData(temp, IsInTable(skillUnit, Tower_ALL))
    IssueImmediateOrder( temp, "stomp")
    local damage = 0
    if(1 == level) then
        damage = 260
    elseif (2 == level) then
        damage = 480
    elseif (3 == level) then
        damage = 700
    elseif (4 == level) then
        damage = 920
    elseif (5 == level) then
        damage = 1140
    else
        damage = 0
    end
    if(0 == damage) then
        return
    end
    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
    local unit
    local effLoc
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            effLoc = GetUnitLoc(unit)
            SetPhyDamage( skillUnit, unit, damage )
            CreateEffAtLoc("Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl", effLoc, 0.5)
            RemoveLocation(effLoc)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end
--力量压制
function A164_T325_Action(  )
    local attacker = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    local damage = GetUnitState(attacker, UNIT_STATE_MAX_LIFE)
    SetRealDamagePoint( attacker,0,600,GetUnitX(defUnit),GetUnitY(defUnit),damage )
    CreateEffAtLoc("Abilities\\Spells\\Orc\\WarStomp\\WarStompCaster.mdl", GetUnitLoc(defUnit), 0.8, 1.8)
end

function A164_T325_Get_probability()
    local attacker = GetEventDamageSource()
    local level = GetUnitAbilityLevel(attacker, GetId('T325'))
    if(5 == level)then
        return GetRandomInt(0, 100) < 16
    elseif(4 == level)then
        return GetRandomInt(0, 100) < 15
    elseif(3 == level)then
        return GetRandomInt(0, 100) < 14
    elseif(2 == level)then
        return GetRandomInt(0, 100) < 13
    else
        return GetRandomInt(0, 100) < 12
    end
end

--巨浪
function A164_T328_Action(unit,defUnit)
    local Lv = GetUnitAbilityLevel(unit, GetId('T328'))
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, "T230", Lv,1)
    IssueTargetOrder( temp, "acidbomb", defUnit )
end

--死亡旋风
function A164_T327_Action()
    local unit = GetTriggerUnit()
    local skillLv = GetUnitAbilityLevel(unit, GetId('T327'))
    local damage
    local magicdamage
    if(1 == skillLv) then
        magicdamage = 500
    elseif (2 == skillLv) then
        magicdamage = 1500
    elseif (3 == skillLv) then
        magicdamage = 2500
    elseif (4 == skillLv) then
        magicdamage = 3500
    elseif (5 == skillLv) then
        magicdamage = 4000
    else
        magicdamage = 0
    end
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local unitG = CreateGroup()
    local defUnit
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    for _ in _loop_() do
        --使用单元组的第一个
        defUnit = FirstOfGroup(unitG)
        --不满足条件就么了
        if (nil == defUnit) then break end
        --已经用完的移出单元组
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and GetUnitState(defUnit,UNIT_STATE_LIFE) > 0) then
            -- if(true == TxShow) then
            --     CreateEffAtLoc("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl", GetUnitLoc(defUnit), 0.5,1)
            -- end
            
            damage = GetUnitState(defUnit, UNIT_STATE_LIFE) * 0.05 * skillLv
            --伤害取整
            damage = math.floor(damage)
            SetMagicDamage(unit, defUnit, magicdamage)
            SetRealDamage(unit, defUnit, damage)
            -- DisplayTextToForce(GetPlayersAll(), magicdamage)
            -- DisplayTextToForce(GetPlayersAll(), damage)
        end
    end
    --清空和删掉单元组
    GroupClear(unitG)
    DestroyGroup(unitG) 
end
