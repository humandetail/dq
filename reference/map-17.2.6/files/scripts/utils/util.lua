local japi = require "jass.japi"
IsDebug = false

function GetId( strName )
    local i=string.byte(strName,1) --(这里的string.byte(id,1)就是把id这个字符串的第1个字符转换成ascii编码的10进制)
    i=i*256+string.byte(strName,2)
    i=i*256+string.byte(strName,3)
    i=i*256+string.byte(strName,4)
    return i
end

function SomeSkillChooseLoc(locA, locB, angle)
    angle = angle or AngleBetweenPoints(locA, locB)
    --local angle = AngleBetweenPoints(locA, locB)
    local loc_x = GetLocationX(locA) + 30 * Cos(math.rad(angle))
    local loc_y = GetLocationY(locA)  + 30 * Sin(math.rad(angle))
    local point = Location(loc_x,loc_y)
    return point
end

local delayFuncs = {}
local delayTimers = {}
local delayPres = {}
local function delayTimeHandler()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, delayTimers)
    DestroyTimer(timer)
    local preArr = delayPres[index]
    if(nil == preArr) then
        delayFuncs[index]()
    else
        delayFuncs[index](table.unpack(preArr))
    end
    delayFuncs[index] = nil
    delayTimers[index] = nil
    delayPres[index] = nil
end

function delayTimeRunFunc( func, time, preArr)
    local index = AddArrAny(delayFuncs, func)
    local timer = CreateTimer()
    TimerStart(timer, time, false, delayTimeHandler)
    delayTimers[index] = timer
    delayPres[index] = preArr
end

--找下这个玩家是放在那个数组的 返回数组下标
function Find_Double_Modle_num(PlayerID)
    local flag = false
    local DoubleARR_Index = -1
    for i,tab in pairs(Player_Index_Arr_Double) do
        for n,m in pairs(tab) do
            if PlayerID == m then
                DoubleARR_Index = i
                flag = true
                break
            end
        end
        if flag then
            break
        end
    end
    flag = nil
    return DoubleARR_Index
end


function DeadToRemoveUnitAndTrig(unit)
    local index = IsInTable(unit, mon_arr)
    mon_arr[index] = nil
    mon_next_pos_index[index] = -1
    DestroyTrigger(mon_damage_trig_arr[index])
    mon_damage_trig_arr[index] = nil
    if(-1 ~= IsInTable(unit, Mon_Mode1_0)) then
        Mon_Mode1_0[IsInTable(unit, Mon_Mode1_0)] = nil
    elseif(-1 ~= IsInTable(unit, Mon_Mode1_1)) then
        Mon_Mode1_1[IsInTable(unit, Mon_Mode1_1)] = nil
    elseif(-1 ~= IsInTable(unit, Mon_Mode1_2)) then
        Mon_Mode1_2[IsInTable(unit, Mon_Mode1_2)] = nil
    elseif(-1 ~= IsInTable(unit, Mon_Mode1_3)) then
        Mon_Mode1_3[IsInTable(unit, Mon_Mode1_3)] = nil
    end
end

local soundTimers = {}
local soundAlls = {}
local function Sound_Over(  )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, soundTimers)
    local sound = soundAlls[index]
    if(nil ~= sound) then
        KillSoundWhenDone(sound)
    end
    DestroyTimer(timer)
    soundTimers[index] = nil
    soundAlls[index] = nil
end
function Play_Sound_By_Unit(soundURL, unit, time )
    local sound = CreateSound(soundURL, false, true, true, 10, 10, "SpellsEAX")
    SetSoundParamsFromLabel(sound, "Whirlwind")
    SetSoundDuration(sound, time * 100)
    AttachSoundToUnit(sound, unit)
    SetSoundVolume(sound, PercentToInt(100, 127))
    StartSound(sound)
    --KillSoundWhenDone(sound)
    local timer = CreateTimer()
    TimerStart(timer, time, false, Sound_Over)
    local index = AddArrAny(soundTimers, timer)
    soundAlls[index] = sound
    return sound
end

function Play_Sound( soundURL, time  )
    local sound = CreateSound(soundURL, false, false, false, 10, 10, "")
    SetSoundParamsFromLabel(sound, "ArrangedTeamInvitation")
    SetSoundDuration(sound, time * 100)
    SetSoundVolume(sound, PercentToInt(100, 127))
    StartSound(sound)
    local timer = CreateTimer()
    TimerStart(timer, time, false, Sound_Over)
    local index = AddArrAny(soundTimers, timer)
    soundAlls[index] = sound
    return sound
end

--判断数组中某个数是否存在
function IsInTable(value, arr)
    if(nil == value) then
        return -1
    end
    for i,v in pairs(arr) do
      if arr[i] == value then
        return i
      end
    end
    return -1
end
A_ITEM_ID = 'i310'
function Has_A_Item( unit )
    if 0 < GetUnitAbilityLevel(unit, GetId('B304')) then
        return true
    end
    if(-1 ~= IsInTable(unit, A111_113_A)) then 
        return true
    end
    if(nil ~= HasItem(unit, GetId(A_ITEM_ID)) ) then
        return true
    else
        return false
    end
end
--挑战BOSS的类型
local Shop_BOSS_List = {
    GetId('m501'),GetId('m502'),GetId('m503'),
    GetId('m511'),GetId('m512'),GetId('m513'),
    GetId('m521'),GetId('m522'),GetId('m523'),
    GetId('m531'),GetId('m532'),GetId('m533'),
    GetId('m541'),GetId('m542'),GetId('m543'),
    GetId('m551'),GetId('m552'),GetId('m553'),
    GetId('m561'),GetId('m562'),GetId('m563'),
    GetId('m571'),GetId('m572'),GetId('m573'),
    GetId('m581'),GetId('m582'),GetId('m583'),
    GetId('m591'),GetId('m592'),GetId('m593'),
    GetId('m601'),GetId('m602'),GetId('m603'),
}
function IsShopBoss( unit )
    local id = GetUnitTypeId(unit)
    if(-1 ~= IsInTable(id, Shop_BOSS_List)) then
        return true
    end
    return false
end

local killCd_Skill_Arr = { 
    GetId('T217'),
    GetId('T227'),
    GetId('T399'),
    GetId('B210')
}
function IsKillCdSkill(unit)
    for i, v in pairs(killCd_Skill_Arr) do
        if(GetUnitAbilityLevel(unit, v) > 0) then
            return true
        end
    end
    return false
end

--神杖额外增加的技能（不包括工程升级）旨在防止无限刷新技能CD
local skill_A_Item_Arr = {
    {"A105","A106"},
    {"A153","A154"}
}

--使用神杖技能发生额外变化
function Use_A_Item(unit)
    UnitAddAbility( unit, GetId('T252') )
    UnitMakeAbilityPermanent( unit, true, GetId("T252") )

    --痛苦女王
    if GetUnitTypeId(unit) == GetId('H078') or GetUnitTypeId(unit) == GetId('G333')  then
        UnitAddAbility( unit, GetId('A350'))
        UnitMakeAbilityPermanent( unit, true, GetId('A350'))
        local skillCD = japi.EXGetAbilityDataReal(japi.EXGetUnitAbility(unit, GetId('A350')), 1, 105)
        japi.EXSetAbilityState(japi.EXGetUnitAbility(unit,GetId('A350')), 1, skillCD)
    end
    --潮汐猎人
    if(GetUnitTypeId(unit) == GetId('H057') or GetUnitTypeId(unit) == GetId('G099')) then
        UnitAddAbility( unit, GetId('A220') )
        UnitRemoveAbility( unit, GetId('A220') )
    end
    --屠夫
    if GetUnitTypeId(unit) == GetId('H079') or GetUnitTypeId(unit) == GetId('G328') then
--[[         SetHeroStr( unit, GetHeroStr(unit, false) + 300, true ) ]]
        UnitAddAbility( unit, GetId('T575') )
        UnitMakeAbilityPermanent( unit, true, GetId("T575") )    
    end
    if GetUnitTypeId(unit) == GetId('H082') or GetUnitTypeId(unit) == GetId('G331') and 0 < GetUnitAbilityLevel(unit, GetId('A364'))   then
        local skillLv = GetUnitAbilityLevel(unit, GetId('A364'))   

            UnitAddAbility( unit, GetId('A365') )
            UnitMakeAbilityPermanent( unit, true, GetId("A365") )
            UnitAddAbility( unit, GetId('A366') )
            UnitMakeAbilityPermanent( unit, true, GetId("A366") )

            SetUnitAbilityLevel(unit, GetId('A365'),skillLv)
            SetUnitAbilityLevel(unit, GetId('A366'),skillLv)
    end
    --暗影萨满 
    if(GetUnitAbilityLevel(unit, GetId('A094')) > 0) then
        UnitAddAbility( unit, GetId('A096') )
        UnitRemoveAbility( unit, GetId('A096') )
    end
    --暗影萨满 皮肤
    if(GetUnitAbilityLevel(unit, GetId('A303')) > 0) then
        UnitAddAbility( unit, GetId('A306') )
        UnitRemoveAbility( unit, GetId('A306') )
    end

    --大鱼人 
    if(GetUnitAbilityLevel(unit, GetId('A033')) > 0 or GetUnitAbilityLevel(unit, GetId('A283')) > 0) then
        UnitAddAbility( unit, GetId('I269') )
        UnitMakeAbilityPermanent( unit, true, GetId("I269") )
    end

    --牛头人酋长
    if GetUnitTypeId(unit) == GetId('H089') or GetUnitTypeId(unit) == GetId('G336') then
        UnitAddAbility( unit, GetId('A393') )
        UnitMakeAbilityPermanent( unit, true, GetId("A393"))
        local skillCD = japi.EXGetAbilityDataReal(japi.EXGetUnitAbility(unit, GetId('A393')), 1, 105)
        japi.EXSetAbilityState(japi.EXGetUnitAbility(unit,GetId('A393')), 1, skillCD)
    end
    
    --地狱领主
    if GetUnitTypeId(unit) == GetId('H088') or GetUnitTypeId(unit) == GetId('G338') then
        UnitAddAbility(unit, GetId('A397'))
        UnitMakeAbilityPermanent(unit, true, GetId("A397"))
        delayTimeRunFunc(A397_CDEnd, 2, {unit})
    end
    
    local skillCD
    for i, v in pairs(skill_A_Item_Arr) do
        if(GetUnitAbilityLevel(unit, GetId(v[1])) > 0) then
            UnitAddAbility(unit, GetId(v[2]))
            UnitMakeAbilityPermanent( unit, true, GetId(v[2]))
            skillCD = japi.EXGetAbilityDataReal(japi.EXGetUnitAbility(unit, GetId(v[2])), 1, 105)
            japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId(v[2])), 1, skillCD)
        end
    end

    --冥界亚龙
    if GetUnitTypeId(unit) == GetId('H090') or GetUnitTypeId(unit) == GetId('G339') then
        A401_Add_A(unit)
    end
--[[     --宙斯 
    if(GetUnitAbilityLevel(unit, GetId('A105')) > 0) then
        UnitAddAbility( unit, GetId('A106') )
        UnitMakeAbilityPermanent( unit, true, GetId("A106") )
    end
    --复仇之魂 
    --local skillLv = GetUnitAbilityLevel(unit, GetId('A152')
    if(GetUnitAbilityLevel(unit, GetId('A153')) > 0) then
        UnitAddAbility( unit, GetId('A154') )
        UnitMakeAbilityPermanent( unit, true, GetId("A154") )
    end ]]
end

--失去神杖技能发生额外变化
function Drop_A_Item(unit)
    if 0 < GetUnitAbilityLevel(unit, GetId('B304')) then
        return
    end

    UnitRemoveAbility( unit, GetId('T252') )

    --痛苦女王
    if GetUnitTypeId(unit) == GetId('H078') or GetUnitTypeId(unit) == GetId('G333')  then
        UnitRemoveAbility( unit, GetId('A350'))
    end
    --潮汐猎人
    if(GetUnitTypeId(unit) == GetId('H057') or GetUnitTypeId(unit) == GetId('G099')) then
        UnitAddAbility( unit, GetId('A219') )
        UnitRemoveAbility( unit, GetId('A219') )
    end
    --屠夫
    if GetUnitTypeId(unit) == GetId('H079') or GetUnitTypeId(unit) == GetId('G328') then
      --[[   SetHeroStr( unit, GetHeroStr(unit, false) - 300, true ) ]]
        UnitRemoveAbility( unit, GetId('T575'))
    end
    --冰魄
    if GetUnitTypeId(unit) == GetId('H082') or GetUnitTypeId(unit) == GetId('G331') then
          UnitRemoveAbility( unit, GetId('A365'))
          UnitRemoveAbility( unit, GetId('A366'))
      end
    --暗影萨满 
    if(GetUnitAbilityLevel(unit, GetId('A095')) > 0)then
        UnitAddAbility( unit, GetId('A114') )
        UnitRemoveAbility( unit, GetId('A114') )
    end
    --暗影萨满 皮肤
    if(GetUnitAbilityLevel(unit, GetId('A304')) > 0)then
        UnitAddAbility( unit, GetId('A307') )
        UnitRemoveAbility( unit, GetId('A307') )
    end
    --大鱼人 
    if(GetUnitAbilityLevel(unit, GetId('A033')) > 0 or GetUnitAbilityLevel(unit, GetId('A283')) > 0) then
        UnitRemoveAbility( unit, GetId('I269') )
    end

    --牛头人酋长
    if GetUnitTypeId(unit) == GetId('H089') or GetUnitTypeId(unit) == GetId('G336') then
        UnitRemoveAbility( unit, GetId('A393') )
    end
    --地狱领主
    if GetUnitTypeId(unit) == GetId('H088') or GetUnitTypeId(unit) == GetId('G338') then
        UnitRemoveAbility(unit, GetId('A397'))
        UnitRemoveAbility(unit, GetId('T722'))
    end
    
    --冥界亚龙
    if GetUnitTypeId(unit) == GetId('H090') or GetUnitTypeId(unit) == GetId('G339') then
        A401_Remove_A(unit)
    end
--[[     --复仇之魂 
    if(GetUnitAbilityLevel(unit, GetId('A153')) > 0) then
        UnitRemoveAbility( unit, GetId('A154') )
    end
    --宙斯 
    if(GetUnitAbilityLevel(unit, GetId('A105')) > 0) then
        UnitRemoveAbility( unit, GetId('A106') )
    end ]]
    for i, v in pairs(skill_A_Item_Arr) do
        if(GetUnitAbilityLevel(unit, GetId(v[2])) > 0) then
            UnitRemoveAbility( unit, GetId(v[2]) )
        end
    end
end

                                             
local temp_arr = {
    [GetId('q001')] = 1,[GetId('q002')] = 1,[GetId('q003')] = 1,[GetId('q006')] = 1,[GetId('q007')] = 1,[GetId('q008')] = 1,
    [GetId('q009')] = 1,[GetId('q010')] = 1,[GetId('q011')] = 1,[GetId('q012')] = 1,[GetId('q013')] = 1,[GetId('q014')] = 1, 
    [GetId('q015')] = 1,[GetId('q016')] = 1,[GetId('q017')] = 1,[GetId('b117')] = 1,[GetId('b118')] = 1,[GetId('b139')] = 1, 
    [GetId('b140')] = 1,[GetId('q019')] = 1,[GetId('q020')] = 1,[GetId('q021')] = 1,[GetId('q022')] = 1,[GetId('q023')] = 1, 
    [GetId('q024')] = 1,[GetId('q025')] = 1,[GetId('q026')] = 1,[GetId('q028')] = 1,[GetId('q029')] = 1,[GetId('q030')] = 1, 
    [GetId('q032')] = 1,[GetId('q033')] = 1,[GetId('q034')] = 1,[GetId('q035')] = 1,[GetId('q036')] = 1,[GetId('q037')] = 1, 
    [GetId('q038')] = 1,[GetId('q039')] = 1,[GetId('q040')] = 1,[GetId('q041')] = 1,[GetId('q042')] = 1,[GetId('q043')] = 1, 
    [GetId('q044')] = 1,[GetId('q045')] = 1,[GetId('q046')] = 1,[GetId('q047')] = 1,[GetId('q050')] = 1,[GetId('q051')] = 1,
    [GetId('q052')] = 1,[GetId('q053')] = 1,[GetId('q054')] = 1,[GetId('q056')] = 1,[GetId('q057')] = 1,[GetId('q058')] = 1,
    [GetId('q059')] = 1,[GetId('q062')] = 1,[GetId('q064')] = 1,[GetId('q069')] = 1,[GetId('q070')] = 1,[GetId('q073')] = 1,
    [GetId('q074')] = 1,[GetId('q075')] = 1,[GetId('q081')] = 1,[GetId('q082')] = 1,[GetId('q084')] = 1,[GetId('q085')] = 1,
    [GetId('q086')] = 1,[GetId('q090')] = 1,[GetId('q093')] = 1,[GetId('q096')] = 1,[GetId('q097')] = 1,[GetId('q098')] = 1,
    [GetId('q099')] = 1,[GetId('q100')] = 1,[GetId('q101')] = 1,[GetId('q102')] = 1,[GetId('q105')] = 1,[GetId('q106')] = 1,
    [GetId('q107')] = 1,[GetId('q109')] = 1,[GetId('q110')] = 1,[GetId('q112')] = 1,[GetId('q111')] = 1,[GetId('q113')] = 1,
    [GetId('q114')] = 1,[GetId('q118')] = 1,[GetId('q119')] = 1,[GetId('q130')] = 1,[GetId('q131')] = 1,[GetId('q132')] = 1,
    [GetId('q133')] = 1,[GetId('q134')] = 1,[GetId('q135')] = 1,[GetId('q136')] = 1,[GetId('q137')] = 1,[GetId('q138')] = 1,
    [GetId('q139')] = 1,[GetId('q140')] = 1,[GetId('q200')] = 1,[GetId('q144')] = 1,[GetId('q146')] = 1,[GetId('q197')] = 1,
    [GetId('q147')] = 1,[GetId('q148')] = 1,[GetId('q149')] = 1,[GetId('b241')] = 1,[GetId('b242')] = 1,
}
function IsTemp( unit )
    local id = GetUnitTypeId(unit)
    if( 1 == temp_arr[id] ) then
        return true
    end
    return false
end

--不触发物品特效的被动 灰烬兜帽等                                                                                                                                                                                                                                                                                                   
local skill_Any_Useless = {
    GetId('A000'),GetId('A075'),GetId('A083'),GetId('A164'),GetId('I001'),GetId('I002'),
    GetId('I167'),GetId('I168'),GetId('I204'),GetId('I205'),GetId('I206'),GetId('I207'),
    GetId('I210'),GetId('I211'),GetId('I219'),GetId('I220'),GetId('I233'),GetId('I243'),
    GetId('I245'),GetId('I248'),GetId('I266'),GetId('I267'),GetId('I274'),GetId('N000'),
    GetId("T329"),GetId("A226"),GetId("A227"),GetId("A228"),GetId("A229"),GetId("A267"),
    GetId("A274"),GetId("I270"),GetId("A285"),GetId("A286"),GetId("A287"),GetId('I324'),
    GetId('I325'),GetId('I326'),
}
function IsUseless( skillId )
    if(-1 ~= IsInTable(skillId, skill_Any_Useless)) then
        return true
    end
    return false
end

--不触发物品特效的被动 灰烬兜帽等                                                                                                                                                                                                                                                                                                   
local skill_Some_Useless = {GetId('A249')}
function IsSomeUseless( skillId ) 
    if(-1 ~= IsInTable(skillId, skill_Some_Useless)) then
        return true
    end
    return false
end

--变身系列技能
skill_bs_id = {
    GetId('A010'),GetId('A110'),GetId('A127'),GetId("A169"),GetId('A239'),GetId('A309'),GetId('A351'),GetId('A373'),GetId('A388')
}
function IsSkill_Bs(unit)
    for i, v in pairs(skill_bs_id) do
        if(GetUnitAbilityLevel(unit, v) > 0) then
            return true
        end
    end
    return false
end

--用于熊灵回归或者小精灵降临这种类似的传送位置
function GetTempUnitLoc(skillTarLoc,dist)
    local unit_loc = skillTarLoc
    for i = 0, 12, 1 do
        unit_loc = PolarProjectionBJ(skillTarLoc,dist,i*30)
        if(IsTerrainPathable(GetLocationX(unit_loc), GetLocationY(unit_loc), PATHING_TYPE_BUILDABILITY) and 2 ~= Game_Mode)
        then

        else
            break
        end
    end
    return unit_loc
end

function GetArrRealLen( arr )
    local len = 0
    for i,v in pairs(arr) do
        if nil ~= v then
            len = len + 1
        end
    end
    return len
end

function GetRandomPro(num)
    if GetRandomReal(1, 100) <= num then
        return true
    else
        return false
    end
end

function CreateTempAndSetAbilityLv( player, loc, angle, abilityId, lv, lifeTime, tempID )
    tempID = tempID or "q001"
    local temp = CreateUnitAtLoc(player, GetId(tempID), loc, angle)
    if nil ~= abilityId and "" ~= abilityId then
        UnitAddAbility( temp, GetId(abilityId) )
        SetUnitAbilityLevel(temp, GetId(abilityId), lv)
    end
    --生存几秒
    UnitApplyTimedLife(temp, GetId("BHwe"), lifeTime)
    return temp
end

function AddArrUnit( arr, unit )
    local i = 1
    while(nil ~= arr[i] and 0 < GetUnitState(arr[i], UNIT_STATE_LIFE))
    do
        i = i + 1
    end
    arr[i] = unit
    return i
end

function AddArrAny( arr, unit )
    local i = 1
    while(nil ~= arr[i])
    do
        i = i + 1
    end
    arr[i] = unit
    return i
end

function GetDistance(unitA, unitB )
    local x_a = GetUnitX(unitA)
    local x_b = GetUnitX(unitB)
    local y_a = GetUnitY(unitA)
    local y_b = GetUnitY(unitB)
    local countX = x_b - x_a
    local countY = y_b - y_a
    return math.sqrt(countY * countY + countX * countX)
end

function CreateEffByUnit(url, unit, attach, time, scale)
    scale = scale or 1.0
    local eff = AddSpecialEffectTarget(url, unit, attach)
    local timer = CreateTimer()
    TimerStart(timer, time, false, Eff_time_end)
    local index = AddArrAny(Timer_Eff_All, timer)
    Eff_ALL[index] = eff
    japi.EXSetEffectSize( eff, scale)
    return eff
end

function CreateEffAtLoc(url, loc, time, scale)
    scale = scale or 1.0
    local eff = AddSpecialEffectLoc(url, loc)
    local timer = CreateTimer()
    TimerStart(timer, time, false, Eff_time_end)
    local index = AddArrAny(Timer_Eff_All, timer)
    Eff_ALL[index] = eff
    japi.EXSetEffectSize( eff, scale)
    return eff
end

function Eff_time_end(  )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, Timer_Eff_All)
    local eff = Eff_ALL[index]
    if(nil ~= eff) then
        DestroyEffect(eff)
    end
    DestroyTimer(timer)
    Timer_Eff_All[index] = nil
    Eff_ALL[index] = nil
end

local DesrotyItemAll = {GetId('i547'),GetId('i548'),GetId('i549'),GetId('i550'),GetId('i546'),GetId('i004'),GetId('i545'),GetId('i544'),GetId('i543'),GetId('i542'),GetId('i541'),GetId('y013'),GetId('i620')}

local function DrstoryItem( item )
    if(nil == item or -1 == IsInTable(GetItemTypeId(item), DesrotyItemAll)) then
        return
    end
    RemoveItem(item)
end

function DropAllItemUnit( unit )
    --幻象和弧光守望者
    if(IsUnitIllusion(unit)) or GetUnitTypeId(unit) == GetId('G119') or GetUnitTypeId(unit) == GetId('G329') then
        return
    end
    local item
    item = UnitRemoveItemFromSlot(unit, 0)
    DrstoryItem(item)
    item = UnitRemoveItemFromSlot(unit, 1)
    DrstoryItem(item)
    item = UnitRemoveItemFromSlot(unit, 2)
    DrstoryItem(item)
    item = UnitRemoveItemFromSlot(unit, 3)
    DrstoryItem(item)
    item = UnitRemoveItemFromSlot(unit, 4)
    DrstoryItem(item)
    item = UnitRemoveItemFromSlot(unit, 5)
    DrstoryItem(item)
end

function CreateTextTagByUnit(content, size, unit, time)
    time = time or 1.0
    local text = CreateTextTag()
    SetTextTagPermanent( text, false )
    SetTextTagText(text, content, size)
    SetTextTagPosUnit(text, unit, 0)
    SetTextTagColor(text, PercentTo255(100), PercentTo255(0), PercentTo255(0), PercentTo255(100))
    SetTextTagVelocity( text, 0.01, 0.05 )
    SetTextTagLifespan( text, time )
    return
end

function SetPhyDamagePoint( atkUnit,delaytime,range,loc_x,loc_y,damage )
    UnitDamagePoint( atkUnit, delaytime, range, loc_x, loc_y, damage, false, false, ATTACK_TYPE_HERO, DAMAGE_TYPE_NORMAL, WEAPON_TYPE_WHOKNOWS )
end

function SetMagicDamagePoint( atkUnit,delaytime,range,loc_x,loc_y,damage )
    UnitDamagePoint( atkUnit, delaytime, range, loc_x, loc_y, damage, false, false, ATTACK_TYPE_NORMAL, DAMAGE_TYPE_MAGIC, WEAPON_TYPE_WHOKNOWS )
end
 
function SetRealDamagePoint( atkUnit,delaytime,range,loc_x,loc_y,damage )
    UnitDamagePoint( atkUnit, delaytime, range, loc_x, loc_y, damage, false, false, ATTACK_TYPE_CHAOS, DAMAGE_TYPE_DIVINE, WEAPON_TYPE_WHOKNOWS )
end

function SetPhyDamage( atkUnit, defUnit, damage )
    UnitDamageTarget( atkUnit, defUnit, damage, false, false, ATTACK_TYPE_HERO, DAMAGE_TYPE_NORMAL, WEAPON_TYPE_WHOKNOWS )
end

function SetMagicDamage( atkUnit, defUnit, damage )
    UnitDamageTarget( atkUnit, defUnit, damage, false, false, ATTACK_TYPE_NORMAL, DAMAGE_TYPE_MAGIC, WEAPON_TYPE_WHOKNOWS )
end

function SetRealDamage( atkUnit, defUnit, damage )
    UnitDamageTarget( atkUnit, defUnit, damage, false, false, ATTACK_TYPE_CHAOS, DAMAGE_TYPE_DIVINE, WEAPON_TYPE_WHOKNOWS )
end

function isMagicDamage(damageC )
    local damageType = ConvertDamageType(damageC)
    if(DAMAGE_TYPE_DIVINE == damageType) then
        return false
    end
    return DAMAGE_TYPE_NORMAL ~= damageType
end

function isPhyDamage(damageC )
    local damageType = ConvertDamageType(damageC)
    if(DAMAGE_TYPE_DIVINE == damageType) then
        return false
    end
    return DAMAGE_TYPE_NORMAL == damageType
end

function isRealDamage(damageC )
    local damageType = ConvertDamageType(damageC)
    if(DAMAGE_TYPE_DIVINE == damageType) then
        return true
    else
        return false
    end
end

function Unit_Ability_Has_Cool_Down(unit, skillID)
    --拿到对应等级的CD
    --japi.EXGetAbilityDataReal(japi.EXGetUnitAbility(unit, GetId('J000')), 1, 105)
    local skillLv = GetUnitAbilityLevel(unit, skillID)
    if(0 >= skillLv) then
        return false
    end
    local costMaNa = japi.EXGetAbilityDataInteger(japi.EXGetUnitAbility(unit, skillID), skillLv, 104)
    --DisplayTextToForce(GetPlayersAll(), costMaNa)
    local coolTime = japi.EXGetAbilityState(japi.EXGetUnitAbility(unit, skillID), 1)
    if(0 == coolTime and costMaNa <= GetUnitState(unit, UNIT_STATE_MANA)) then
        return true
    end
    --DisplayTextToForce(GetPlayersAll(), "SHIBAI")
    return false
end

function Unit_Item_Has_Cool_Down(unit, item, skillID)
    if(nil == item) then
        return false
    end
    local coolTime = japi.EXGetAbilityState(japi.EXGetUnitAbility(unit, skillID), 1)
    if(0 == coolTime) then
        return true
    end
    return false
end

function Get_UnitData_By_ID(unitID, pro)
    return japi.EXExecuteScript("(require'jass.slk').unit[" .. unitID .. "]." .. pro)
end

function Get_ItemData_By_ID(itemID, pro)
    return japi.EXExecuteScript("(require'jass.slk').item[" .. itemID .. "]." .. pro)
end

function Get_AbilityData_By_ID(itemID, pro)
    return japi.EXExecuteScript("(require'jass.slk').ability[" .. itemID .. "]." .. pro)
end

function UnitKillUnit( unit, defUnit )
    local temp = CreateUnitAtLoc(GetOwningPlayer(unit), GetId("q025"), GetUnitLoc(unit), 0)
    UnitApplyTimedLife(temp, GetId("BHwe"), 0.5)
    SetUnitUserData(temp, GetUnitUserData(unit))
    SetRealDamage(temp, defUnit, 10000000)
end

function UnitIsHero(unit)
    return 0 < GetUnitAbilityLevel(unit, GetId('N534')) and IsUnitType(unit, UNIT_TYPE_SAPPER)
end

function DisplayTextToAll(message, durTime)
    for i = 0, 3, 1 do
        DisplayTimedTextToPlayer( Player(i), 0, 0, durTime, message)
    end
end

function DisplayTextToAllAndPlay11(message, durTime)
    for i = 0, 15, 1 do
        DisplayTimedTextToPlayer( Player(i), 0, 0, durTime, message)
    end
end


function Split(szFullString, szSeparator)  
    local nFindStartIndex = 1  
    local nSplitIndex = 1  
    local nSplitArray = {}  
    while true do  
       local nFindLastIndex = string.find(szFullString, szSeparator, nFindStartIndex)  
       if not nFindLastIndex then  
        nSplitArray[nSplitIndex] = string.sub(szFullString, nFindStartIndex, string.len(szFullString))  
        break  
       end  
       nSplitArray[nSplitIndex] = string.sub(szFullString, nFindStartIndex, nFindLastIndex - 1)  
       nFindStartIndex = nFindLastIndex + string.len(szSeparator)  
       nSplitIndex = nSplitIndex + 1  
    end  
    return nSplitArray  
end 

local workerID = {
    GetId('w001'),GetId('g002'),GetId('g003'),GetId('g004'),GetId('g005'), 
    GetId('g006'),GetId('g007'),GetId('g008'),GetId('g009'),GetId('g010'),
    GetId('g011'),GetId('g012'),GetId('g013'),GetId('g014'),GetId('g015'),
    GetId('g016'),GetId('g017'),GetId('g018'),GetId('g019'),GetId('g020'),
    GetId('g021'),GetId('g022'),GetId('g023'),GetId('g024'),GetId('g025'),
    GetId('g026'),GetId('g027'),GetId('g028'),GetId('g029'),GetId('g030'),
    GetId('g031'),GetId('g032'),GetId('g033'),GetId('g034'),GetId('g035'),
    GetId('g036'),
}
function IsWorker( unit )
    local id = GetUnitTypeId(unit)
    if(-1 ~= IsInTable(id, workerID)) then
        return true
    end
    return false
end

local boxID = {GetId('w000'), GetId('g200'), GetId('g201'), GetId('g202'), GetId('g203'), GetId('g204'), GetId('g205'), GetId('g206'), GetId('g207')}
function IsBOX( unit )
    local id = GetUnitTypeId(unit)
    if(-1 ~= IsInTable(id, boxID)) then
        return true
    end
    return false
end

function IsGoldMonster( unit )
    if(GetUnitTypeId(unit) == GetId('m999') or GetUnitTypeId(unit) == GetId('m998')) then
        return true
    end
    return false
end

function IsPlayerMonster(playerID,unit)
    local MonsterArr = {}
    if(0 == playerID) then
        MonsterArr = Mon_Mode1_0
    elseif(1 == playerID) then
        MonsterArr = Mon_Mode1_1
    elseif(2 == playerID) then
        MonsterArr = Mon_Mode1_2
    elseif(3 == playerID) then
        MonsterArr = Mon_Mode1_3
    end
    if(-1 ~= IsInTable(unit, MonsterArr)) then
        return true
    end
    return false
end

function GetUnitLifePre( unit )
    local curLife = GetUnitState(unit, UNIT_STATE_LIFE)
    local maxLife = GetUnitState(unit, UNIT_STATE_MAX_LIFE)
    return curLife / maxLife
end

function UnitIsPlayer(unit)
    local player = GetOwningPlayer(unit)
    return player == Player(0) or player == Player(1) or player == Player(2) or player == Player(3)
end

function GetPlayerNameStr(player)
    local colorStr = "|cffffcc00"
    local index = GetPlayerId(player)
    if(0 == index) then
        colorStr = "|cFFF00000"
    elseif(1 == index) then
        colorStr = "|c000000FF"
    elseif(2 == index) then
        colorStr = "|c000EEEEE"
    elseif(3 == index) then
        colorStr = "|c77700077"
    elseif(11 == index) then
        colorStr = "|c44400000"
    end
    return colorStr .. GetPlayerName(player) .. "|r"
end

function SetPlayerColorToText(playerID, txt)
    local colorStr = "|cffffcc00"
    if(0 == playerID) then
        colorStr = "|cFFF00000"
    elseif(1 == playerID) then
        colorStr = "|c000000FF"
    elseif(2 == playerID) then
        colorStr = "|c000EEEEE"
    elseif(3 == playerID) then
        colorStr = "|c77700077"
    elseif(11 == playerID) then
        colorStr = "|c44400000"
    end
    return colorStr .. txt .. "|r"
end

--设置颜色
--0：系统黄色
--1：白色
--2：绿色
--3：蓝色
--4：紫色
--5：橙色
--6：红色
function SetTextColor(txt, colorID)
    local colorStr = "|cffffcc00"
    if 1 == colorID then
        colorStr = "|cffFFFFFF"
    elseif 2 == colorID then
        colorStr = "|cff66CD00"
    elseif 3 == colorID then
        colorStr = "|cff5CACEE"
    elseif 4 == colorID then
        colorStr = "|cffE066FF"
    elseif 5 == colorID then 
        colorStr = "|cffEE7621"
    elseif 6 == colorID then
        colorStr = "|cFFF00000"
    end
    return colorStr .. txt .. "|r"
end
function DebugLog(text)
    if(IsDebug)then
        DisplayTextToAll(text, 2)
    end
end

--将GetID转化为字符串
function StringTypeID(AsciiID)
    local IdList = {}
    local FloorId 
    for i = 1 , 4 , 1 do
        local OAsciiID = AsciiID 
        AsciiID,FloorId = math.modf(AsciiID / 256)
        IdList[i] = OAsciiID - AsciiID * 256
    end
    local TypeID = string.char(IdList[4],IdList[3],IdList[2],IdList[1])
    return TypeID
end

--取最值
function Arr_Max_Min(...)
    local Arr_Number = {...}
    local Max_Nu = Arr_Number[1]
    local Min_Nu = Arr_Number[1]
    for i, v in ipairs(Arr_Number) do 
		if (nil ~= v and 0 < v )then 
			--最大值
            if (v > Max_Nu) then 
                Max_Nu = v
            end 
			--最小值
            if (v < Min_Nu) then 
                Min_Nu = v
            end 
        end
	end
	return Max_Nu, Min_Nu
end
--测试需要打印的信息，删除全局搜他删掉就好了
--打印
function print_test(message, time)
    if not time then time = 5 end
    DisplayTextToAll(message,time)
end

function print_player(playerID,text)
    if nil == text or "" == text or playerID > 3 or playerID < 0 then
        return
    end
    DisplayTextToPlayer(Player(playerID), 0, 0, text)
end

function PlayerAddGold(player, gold) 
    local tarGold = GetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD) + gold
    if 0 > tarGold then
        tarGold = 0
    end
    SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, tarGold)
end

function PlayerAddWood(player, wood) 
    local tarWood = GetPlayerState( player, PLAYER_STATE_RESOURCE_LUMBER) + wood
    if 0 > tarWood then
        tarWood = 0
    end
    SetPlayerState( player, PLAYER_STATE_RESOURCE_LUMBER, tarWood)
end

--保留1位小数点
function GetNumDecimal(number, n)
    if nil == n then
        n = 1
    end
    local str = "%0.".. n .."f"
    str = string.format(str, number)
    local strArr = Split(str, ".")
    if 2 == #strArr then
        --DisplayTextToAll(strArr[1] .. "." .. strArr[2])
        local charStr = ""
        for i = 1, #strArr[2], 1 do 
            charStr = string.sub(strArr[2], i, 1)
            if "0" ~= charStr then
                return tonumber(str)
            end
        end
        return tonumber(strArr[1])
    else
        return tonumber(str)
    end
end

--runtime.handle_level = 0级别时handle不再为nil而为0，故此将此类判断封装便于切换。单位、玩家、特效、物品、计时器、(func？)等皆为handle
function IsHandle(handle)
    if nil == handle or 0 == handle then
        --不是 为nil
        return false
    end
    --是
    return true
end

function RangeUnitAction(loc, range, func, pros)
    pros = pros or {}
    local locX = GetLocationX(loc)
    local locY = GetLocationY(loc)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, locX, locY, range, null)
    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (false == IsHandle(unit)) then break end
        GroupRemoveUnit(unitG, unit)
        if not IsUnitType(unit, UNIT_TYPE_DEAD) then
            func(unit, table.unpack(pros))
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

--RangeUnitAction(loc, 300, A137_Damage,{self,data[4],temp})

--是否是召唤物
function IsSummon(unit)
    if not unit then
        return false
    end
    if 
        GetUnitTypeId(unit) ~= GetId('b235') and 
        GetUnitTypeId(unit) ~= GetId('b236') and 
        GetUnitTypeId(unit) ~= GetId('b237') and 
        GetUnitTypeId(unit) ~= GetId('b238') and 
        0 >= GetUnitAbilityLevel(unit, GetId('Aloc')) and 
        false == IsTemp(unit) and 
        IsUnitType(unit, UNIT_TYPE_SUMMONED)
    then
        return true
    end
    return false
end



--获取目标点周围的单位（排除建筑）
--campType：阵营类型 0：全部（默认） 1：友军 2：敌军
function GetLocRange(loc, range, campType)
    local locX = GetLocationX(loc)
    local locY = GetLocationY(loc)
    local unitG = CreateGroup()
    local unitArr = {}
    campType = campType or 0
    if nil == includeSelf then
        includeSelf = false
    end
    GroupEnumUnitsInRange(unitG, locX, locY, range, null)
    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if false == IsHandle(unit) then break end
        GroupRemoveUnit(unitG, unit)
        if not IsUnitType(unit, UNIT_TYPE_DEAD) then
            if 1 == campType and not IsUnitOwnedByPlayer(mon, Player(11)) then
                AddArrAny(unitArr, unit)
            elseif 2 == campType and IsUnitOwnedByPlayer(mon, Player(11)) then
                AddArrAny(unitArr, unit)
            else
                AddArrAny(unitArr, unit)
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    return unitArr
end

--获取单位周围的单位（排除建筑）
--campType：阵营类型 0：全部（默认） 1：友军 2：敌军
function GetUnitRange(source, range, campType)
    local loc = GetUnitLoc(source)
    return GetUnitRange(loc, range, campType)
end