local japi = require "jass.japi"
function WAbility_initAbility( )
    local skillID = GetSpellAbilityId()
    local unit = GetTriggerUnit()
    if(false == IsWorker(unit)) then
        return
    end
    if(skillID == GetId('W002')) then
        UnitRemoveAbility(unit, GetId("W001"))
        UnitAddAbility(unit, GetId("W012"))
        UnitMakeAbilityPermanent( unit, true, GetId("W012") )
    elseif(skillID == GetId('W003')) then
        UnitRemoveAbility(unit, GetId("W001"))
        UnitAddAbility(unit, GetId("W013"))
        UnitMakeAbilityPermanent( unit, true, GetId("W013") )
    elseif(skillID == GetId('W004')) then
        UnitRemoveAbility(unit, GetId("W001"))
        UnitAddAbility(unit, GetId("W014"))
        UnitMakeAbilityPermanent( unit, true, GetId("W014") )
    elseif(skillID == GetId('W005')) then
        UnitRemoveAbility(unit, GetId("W001"))
        UnitAddAbility(unit, GetId("W015"))
        UnitMakeAbilityPermanent( unit, true, GetId("W015") )
    elseif(skillID == GetId('W006')) then
        UnitRemoveAbility(unit, GetId("W001"))
        UnitAddAbility(unit, GetId("W016"))
        UnitMakeAbilityPermanent( unit, true, GetId("W016") )
    elseif(skillID == GetId('W007')) then
        UnitRemoveAbility(unit, GetId("W001"))
        UnitAddAbility(unit, GetId("W017"))
        UnitMakeAbilityPermanent( unit, true, GetId("W017") )
    elseif(skillID == GetId('W008')) then
        UnitRemoveAbility(unit, GetId("W001"))
        UnitAddAbility(unit, GetId("W018"))
        UnitMakeAbilityPermanent( unit, true, GetId("W018") )
    elseif(skillID == GetId('W009')) then
        UnitRemoveAbility(unit, GetId("W001"))
        UnitAddAbility(unit, GetId("W019"))
        UnitMakeAbilityPermanent( unit, true, GetId("W019") )
    elseif(skillID == GetId('W010')) then
        UnitRemoveAbility(unit, GetId("W001"))
        UnitAddAbility(unit, GetId("W020"))
        UnitMakeAbilityPermanent( unit, true, GetId("W020") )
    elseif(skillID == GetId('W011')) then
        UnitRemoveAbility(unit, GetId("W001"))
        UnitAddAbility(unit, GetId("W021"))
        UnitMakeAbilityPermanent( unit, true, GetId("W021") )
    end
end
W012_Timer = {}
W012_Unit = {}
local function W012_Time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, W012_Timer)
    local unit = W012_Unit[index]
    --UnitResetCooldown(unit)
    japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('W012')), 1, 0)
    DestroyTimer(timer)
    W012_Timer[index] = nil
    W012_Unit[index] = nil
end
local function W012_return_item_ID( item, tower_arr)
    local id = GetItemTypeId(item)
    local indexID = tower_arr[1]
    while(indexID <= tower_arr[2]) do
        if(id == GetId("i" .. indexID)) then
            return indexID
        end
        indexID = indexID + 1
    end
    return -1
end
function W012_Random_Tower(item, flag)
    local itemIndex
    local tower_arr
    if(1 == flag) then
        tower_arr = Item_Tower_N
    elseif(2 == flag) then
        tower_arr = Item_Tower_R
    elseif(3 == flag) then
        tower_arr = Item_Tower_SR
    end
    itemIndex = W012_return_item_ID(item, tower_arr)
    if(-1 == itemIndex) then
        return
    end
    local randomX = GetRandomInt(1, tower_arr[2] - tower_arr[1])
    local tower_index = itemIndex + randomX
    if(tower_index > tower_arr[2]) then
        tower_index = tower_arr[1] + tower_index - tower_arr[2] - 1
    end
    return "i" .. tower_index
end


function WAbility_W012()
    local skillID = GetSpellAbilityId()
    if(skillID ~= GetId('W012')) then
        return
    end
    local unit = GetTriggerUnit()
    local item = UnitItemInSlot(unit, 0)
    if(-1 ~= IsInTable(GetItemTypeId(item), Rshop_Items)) then
        DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00变强资格商店卡片不可置换。|r") 
        local index = IsInTable(unit, W012_Unit)
        local timer
        if(-1 ~= index) then
            local timer = W012_Timer[index]
            if(nil ~= timer) then
                DestroyTimer(timer)
                W012_Timer[index] = nil
                W012_Unit[index] = nil
            end
        end
        timer = CreateTimer()
        TimerStart(timer, 0.1, false, W012_Time_end)
        index = AddArrAny(W012_Timer, timer)
        W012_Unit[index] = unit
        return
    end

    if(nil == item or 13 < GetItemLevel(item) or 11 > GetItemLevel(item)) then
        DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00请确认物品栏第一格是N、R、SR卡片。|r") 
        local index = IsInTable(unit, W012_Unit)
        local timer
        if(-1 ~= index) then
            local timer = W012_Timer[index]
            if(nil ~= timer) then
                DestroyTimer(timer)
                W012_Timer[index] = nil
                W012_Unit[index] = nil
            end
        end
        timer = CreateTimer()
        TimerStart(timer, 0.1, false, W012_Time_end)
        index = AddArrAny(W012_Timer, timer)
        W012_Unit[index] = unit
        return
    end
    local itemID
    if(11 == GetItemLevel(item)) then
        itemID = W012_Random_Tower(item, 1)
    elseif(12 == GetItemLevel(item)) then
        itemID = W012_Random_Tower(item, 2)
    elseif(13 == GetItemLevel(item)) then
        itemID = W012_Random_Tower(item, 3)
    end
    RemoveItem(item)
    UnitAddItem( unit, CreateItem(GetId(itemID), GetUnitX(unit), GetUnitY(unit)) )
    DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00置换完毕。|r")
end

function WAbility_W013(realAtker)
    if(nil == realAtker or false == IsUnitType(realAtker, UNIT_TYPE_HERO)) then
        return
    end
    local playerIndex = GetPlayerId(GetOwningPlayer(realAtker))
    local unit = Player_Build_Unit[playerIndex + 1]
    local flag = 1
    local level = GetUnitAbilityLevel(unit, GetId('W013'))
    if(0 == level) then
        return
    end
    if(1 == level) then
        flag = 1.04
    elseif(2 == level) then
        flag = 1.08
    elseif(3 == level) then
        flag = 1.12
    elseif(4 == level) then
        flag = 1.16
    elseif(5 == level) then
        flag = 1.2
    end
    japi.EXSetEventDamage(japi.GetEventDamage(0) * flag)
end

function WAbility_W014()
    local skillID = GetSpellAbilityId()
    if(skillID ~= GetId('W014')) then
        return
    end
    local unit = GetTriggerUnit()
    local level = GetUnitAbilityLevel(unit, GetId('W014'))
    local itmeID = 401
    if(2 == level) then
        itmeID = GetRandomInt(401, 402)
    elseif(3 == level) then
        itmeID = GetRandomInt(401, 403)
    elseif(4 == level) then
        itmeID = GetRandomInt(401, 404)
    elseif(5 == level) then
        itmeID = GetRandomInt(402, 404)
    end
    UnitAddItem( unit, CreateItem(GetId("i" .. itmeID), GetUnitX(unit), GetUnitY(unit)) )
    itmeID = 411
    if(2 == level) then
        itmeID = GetRandomInt(411, 412)
    elseif(3 == level) then
        itmeID = GetRandomInt(411, 413)
    elseif(4 == level) then
        itmeID = GetRandomInt(411, 414)
    elseif(5 == level) then
        itmeID = GetRandomInt(412, 414)
    end
    UnitAddItem( unit, CreateItem(GetId("i" .. itmeID), GetUnitX(unit), GetUnitY(unit)) )
end

function WAbility_W015(killUnit, deathUnit)
    if(nil == killUnit) then
        return
    end
    local playerIndex = GetPlayerId(GetOwningPlayer(killUnit))
    local unit = Player_Build_Unit[playerIndex + 1]
    local level = GetUnitAbilityLevel(unit, GetId('W015'))
    local addMoney = 0
    if(0 == level) then
        return
    end
    if(1 == level) then
        addMoney = 5
    elseif(2 == level) then
        addMoney = 9
    elseif(3 == level) then
        addMoney = 14
    elseif(4 == level) then
        addMoney = 20
    elseif(5 == level) then
        addMoney = 27
    end

    local text = CreateTextTag()
    SetTextTagPermanent( text, false )
    SetTextTagText(text, "+" .. addMoney, 0.025)
    SetTextTagPosUnit(text, deathUnit, -50)
    local x_sped = 0 --0.005~0.025
    local y_sped = 0.04 --0.025~0.07
    SetTextTagVelocity( text, x_sped, y_sped )
    SetTextTagLifespan( text, 0.5 )
    SetTextTagColor(text, 255, 204, 0, PercentTo255(100))
    SetPlayerState( GetOwningPlayer(killUnit), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(GetOwningPlayer(killUnit), PLAYER_STATE_RESOURCE_GOLD) + addMoney )
end

local function CheckItemSR( item )
    if(13 == GetItemLevel(item)) then
        return true
    end
    return false
end
local function CheckItemR( item )
    if(12 == GetItemLevel(item)) then
        return true
    end
    return false
end
local function CheckItemN( item )
    if(11 == GetItemLevel(item)) then
        return true
    end
    return false
end

local function SRshop_Check(unit)
    local changeItems = {}
    local soltIndex = 0
    local item
    while(6 > soltIndex and 6 > #changeItems) do
        item = UnitItemInSlot(unit, soltIndex)
        if(nil ~= item and CheckItemSR(item)) then
            changeItems[#changeItems + 1] = item
        end
        soltIndex = soltIndex + 1
    end
    return changeItems
end

local function Rshop_Check(unit)
    local changeItems = {}
    local soltIndex = 0
    local item
    while(6 > soltIndex and 3 > #changeItems) do
        item = UnitItemInSlot(unit, soltIndex)
        if(nil ~= item and CheckItemR(item)) then
            changeItems[#changeItems + 1] = item
        end
        soltIndex = soltIndex + 1
    end
    return changeItems
end

local function Nshop_Check(unit)
    local changeItems = {}
    local soltIndex = 0
    local item
    while(6 > soltIndex and 3 > #changeItems) do
        item = UnitItemInSlot(unit, soltIndex)
        if(nil ~= item and CheckItemN(item)) then
            changeItems[#changeItems + 1] = item
        end
        soltIndex = soltIndex + 1
    end
    return changeItems
end

W016_Timer = {}
W016_Unit = {}
local function W016_Time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, W016_Timer)
    local unit = W016_Unit[index]
    --UnitResetCooldown(unit)
    japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('W016')), 1, 0)
    DestroyTimer(timer)
    W016_Timer[index] = nil
    W016_Unit[index] = nil
end

function WAbility_W016()
    local skillID = GetSpellAbilityId()
    if(skillID ~= GetId('W016')) then
        return
    end
    local unit = GetTriggerUnit()
    local changeItems = Nshop_Check(unit)
    if(3 <= #changeItems) then
        for i, v in pairs(changeItems) do
            RemoveItem(v)
        end
        UnitAddItem( unit, CreateItem(GetId(RandomR()), GetUnitX(unit), GetUnitY(unit)) )
        return
    end
    changeItems = Rshop_Check(unit)
    if(3 <= #changeItems) then
        for i, v in pairs(changeItems) do
            RemoveItem(v)
        end
        UnitAddItem( unit, CreateItem(GetId(RandomSR()), GetUnitX(unit), GetUnitY(unit)) )
        return
    end
    changeItems = SRshop_Check(unit)
    if(6 <= #changeItems) then
        for i, v in pairs(changeItems) do
            RemoveItem(v)
        end
        UnitAddItem( unit, CreateItem(GetId(RandomSSR()), GetUnitX(unit), GetUnitY(unit)) )
        return
    end

    DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00请确认物品栏有3张相同品质卡片或者6张SR品质的卡片。|r")
    local index = IsInTable(unit, W016_Unit)
    local timer
    if(-1 ~= index) then
        local timer = W016_Timer[index]
        if(nil ~= timer) then
            DestroyTimer(timer)
            W016_Timer[index] = nil
            W016_Unit[index] = nil
        end
    end
    timer = CreateTimer()
    TimerStart(timer, 0.1, false, W016_Time_end)
    index = AddArrAny(W016_Timer, timer)
    W016_Unit[index] = unit
end

function WAbility_W017(killUnit)
    local randomNum = 0
    local playerIndex = GetPlayerId(GetOwningPlayer(killUnit))
    local unit = Player_Build_Unit[playerIndex + 1]
    local level = GetUnitAbilityLevel(unit, GetId('W017'))
    if(0 == level) then
        randomNum = 0
    elseif(1 == level) then
        randomNum = 10
    elseif(2 == level) then
        randomNum = 13
    elseif(3 == level) then
        randomNum = 16
    elseif(4 == level) then
        randomNum = 19
    elseif(5 == level) then
        randomNum = 24
    end
    return randomNum
end

W018_Timer = {}
W018_Unit = {}
local function W018_Time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, W018_Timer)
    local unit = W018_Unit[index]
    --UnitResetCooldown(unit)
    japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('W018')), 1, 0)
    DestroyTimer(timer)
    W018_Timer[index] = nil
    W018_Unit[index] = nil
end

local function W018ReturnCD(unit)
    local index = IsInTable(unit, W018_Unit)
    local timer
    if(-1 ~= index) then
        local timer = W018_Timer[index]
        if(nil ~= timer) then
            DestroyTimer(timer)
            W018_Timer[index] = nil
            W018_Unit[index] = nil
        end
    end
    timer = CreateTimer()
    TimerStart(timer, 0.1, false, W018_Time_end)
    index = AddArrAny(W018_Timer, timer)
    W018_Unit[index] = unit
end

function WAbility_W018(unit,defUnit)
    local skillID = GetSpellAbilityId()
    if(skillID ~= GetId('W018')) then
        return
    end
    local player = GetOwningPlayer(unit)
    if(player ~= GetOwningPlayer(defUnit)) then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00只能移动自己的塔哦。|r")
        W018ReturnCD(unit)
        return
    end
    if(IsBOX(defUnit)) then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00不能移动能量圈哦。|r")
        W018ReturnCD(unit)
        return
    end
    local unit_loc = GetUnitLoc(unit)
    if(IsTerrainPathable(GetLocationX(unit_loc), GetLocationY(unit_loc), PATHING_TYPE_BUILDABILITY)) then
        unit_loc = GetTempUnitLoc(unit_loc,250)
        if(IsTerrainPathable(GetLocationX(unit_loc), GetLocationY(unit_loc), PATHING_TYPE_BUILDABILITY)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00对不起，您的工人所在的位置无法召唤单位。|r")
            W018ReturnCD(unit)
            return
        end
    end
    SetUnitPositionLoc(defUnit, unit_loc)
    CreateEffByUnit("Abilities\\Spells\\Other\\Charm\\CharmTarget.mdl", defUnit, "origin", 1.0)
end

local W019_Add_Attr = {}

local function W019_Lv_Up(build_Unit)
    for i, v in pairs(Tower_ALL) do
        if(GetOwningPlayer(v) == GetOwningPlayer(build_Unit)) then
            WAbility_W019(v,GetUnitLevel(v))
        end
    end
end

function WAbility_W019(unit,level)
    if(nil == unit or 0 == level or false == IsUnitType(unit, UNIT_TYPE_HERO)) then
        return
    end
    if CheckPlayerHasShopItem(GetPlayerId(GetOwningPlayer(unit)), "BOXITEM038") then
        return
    end

    local playerIndex = GetPlayerId(GetOwningPlayer(unit))
    local build_Unit = Player_Build_Unit[playerIndex + 1]
    local build_Unit_level = GetUnitAbilityLevel(build_Unit, GetId('W019'))
    if(build_Unit_level <= 0) then
        return
    end

    local index = IsInTable(unit, Tower_ALL)
    local old_Add_Attr = W019_Add_Attr[index]
    local add_Attr = math.floor((build_Unit_level * 0.5 + 0.5) * level)

    if(old_Add_Attr == add_Attr) then
        return
    end

    if(old_Add_Attr ~= nil and old_Add_Attr ~= 0) then
        SetHeroStr(unit,GetHeroStr(unit,false) - old_Add_Attr,true)
        SetHeroAgi(unit,GetHeroAgi(unit,false) - old_Add_Attr,true)
        SetHeroInt(unit,GetHeroInt(unit,false) - old_Add_Attr,true)
    end
--[[     DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "old_Add_Attr"..old_Add_Attr)
    DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "add_Attr"..add_Attr) ]]

    SetHeroStr(unit,GetHeroStr(unit,false) + add_Attr,true)
    SetHeroAgi(unit,GetHeroAgi(unit,false) + add_Attr,true)
    SetHeroInt(unit,GetHeroInt(unit,false) + add_Attr,true)
    W019_Add_Attr[index] = add_Attr
end

W020_Timer = {}
W020_Unit = {}
local function W020_Time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, W020_Timer)
    local unit = W020_Unit[index]
    japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('W020')), 1, 0)
    DestroyTimer(timer)
    W020_Timer[index] = nil
    W020_Unit[index] = nil
end

local function W020ReturnCD(unit)
    local index = IsInTable(unit, W020_Unit)
    local timer
    if(-1 ~= index) then
        local timer = W020_Timer[index]
        if(nil ~= timer) then
            DestroyTimer(timer)
            W020_Timer[index] = nil
            W020_Unit[index] = nil
        end
    end
    timer = CreateTimer()
    TimerStart(timer, 0.1, false, W020_Time_end)
    index = AddArrAny(W020_Timer, timer)
    W020_Unit[index] = unit
end

function WAbility_W020(unit,defUnit)
    local skillID = GetSpellAbilityId()
    if(skillID ~= GetId('W020')) then
        return
    end
    local player = GetOwningPlayer(unit)
    if(player ~= GetOwningPlayer(defUnit)) then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00只能升级自己的塔哦。|r")
        W020ReturnCD(unit)
        return
    end
    local curLv = GetUnitLevel(defUnit)
    if(30 == curLv) then
        DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 4, "|cffffcc00不能升级满级单位哦。|r" )
        W020ReturnCD(unit)
        return
    end
    if(IsUnitIllusion(defUnit))then
        DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 4, "|cffffcc00你想升级的单位是幻象..|r" )
        W020ReturnCD(unit)
        return
    end
    UnitAddAbility(defUnit, GetId('T413'))
    local count = 0
    for i = 1, curLv, 1 do
        if(0 == count) then
            count = 20
        elseif(curLv == i) then
            count = count * 1.4 + 20 * (i + 1) - count
        else
            count = count * 1.4 + 20 * (i + 1)
        end
    end
    AddHeroXP(defUnit, math.floor(count), true)
    --CreateEffByUnit("Abilities\\Spells\\Other\\Levelup\\LevelupCaster.mdl", defUnit, "origin", 1.0)
    --刀圈秋季本 炉火纯青
    Mall_ActivityTask_Update_Autumn(player,8, 1)
end

function WAbility_W021()
    local skillID = GetSpellAbilityId()
    if(skillID ~= GetId('W021')) then
        return
    end
    local unit = GetTriggerUnit()
    local level = GetUnitAbilityLevel(unit, GetId('W021'))
    if(1 == level) then
        UnitAddItem( unit, CreateItem(GetId("i001"), GetUnitX(unit), GetUnitY(unit)) )
    elseif(2 == level) then
        UnitAddItem( unit, CreateItem(GetId("i001"), GetUnitX(unit), GetUnitY(unit)) )
        UnitAddItem( unit, CreateItem(GetId("i001"), GetUnitX(unit), GetUnitY(unit)) )
    elseif(3 == level) then
        UnitAddItem( unit, CreateItem(GetId("i002"), GetUnitX(unit), GetUnitY(unit)) )
    elseif(4 == level) then
        UnitAddItem( unit, CreateItem(GetId("i003"), GetUnitX(unit), GetUnitY(unit)) )
    elseif(5 == level) then
        UnitAddItem( unit, CreateItem(GetId("i005"), GetUnitX(unit), GetUnitY(unit)) )
    end
    --刀圈春季战令 天命眷属
    Mall_ActivityTask_Update_Spring(GetOwningPlayer(unit),4,1)
end

function WAbility_Up_Lv()
    local abilityId = ''
    local lv = 0
    for i, v in pairs(Player_Build_Unit) do
        if(nil ~= v) then
            abilityId = 'W012'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                SetUnitAbilityLevel(v, GetId(abilityId), GetUnitAbilityLevel(v, GetId(abilityId)) + 1)
            end
            abilityId = 'W013'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                SetUnitAbilityLevel(v, GetId(abilityId), GetUnitAbilityLevel(v, GetId(abilityId)) + 1)
            end
            abilityId = 'W014'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                SetUnitAbilityLevel(v, GetId(abilityId), GetUnitAbilityLevel(v, GetId(abilityId)) + 1)
            end
            abilityId = 'W015'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                SetUnitAbilityLevel(v, GetId(abilityId), GetUnitAbilityLevel(v, GetId(abilityId)) + 1)
            end
            abilityId = 'W016'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                SetUnitAbilityLevel(v, GetId(abilityId), GetUnitAbilityLevel(v, GetId(abilityId)) + 1)
            end
            abilityId = 'W017'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                SetUnitAbilityLevel(v, GetId(abilityId), GetUnitAbilityLevel(v, GetId(abilityId)) + 1)
            end
            abilityId = 'W018'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                SetUnitAbilityLevel(v, GetId(abilityId), GetUnitAbilityLevel(v, GetId(abilityId)) + 1)
            end
            abilityId = 'W019'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                SetUnitAbilityLevel(v, GetId(abilityId), GetUnitAbilityLevel(v, GetId(abilityId)) + 1)
                W019_Lv_Up(v)
            end
            abilityId = 'W020'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                SetUnitAbilityLevel(v, GetId(abilityId), GetUnitAbilityLevel(v, GetId(abilityId)) + 1)
            end
            abilityId = 'W021'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                SetUnitAbilityLevel(v, GetId(abilityId), GetUnitAbilityLevel(v, GetId(abilityId)) + 1)
            end
        end
	end
end

function WAbility_Remove()
    local abilityId = ''
    local lv = 0
    for i, v in pairs(Player_Build_Unit) do
        if(nil ~= v) then
            abilityId = 'S001'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                UnitRemoveAbility( v, GetId(abilityId) )
            end
            abilityId = 'S031'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                UnitRemoveAbility( v, GetId(abilityId) )
            end
            abilityId = 'W001'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                UnitRemoveAbility( v, GetId(abilityId) )
            end
            abilityId = 'W012'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                UnitRemoveAbility( v, GetId(abilityId) )
            end
            abilityId = 'W013'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                UnitRemoveAbility( v, GetId(abilityId) )
            end
            abilityId = 'W014'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                UnitRemoveAbility( v, GetId(abilityId) )
            end
            abilityId = 'W015'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                UnitRemoveAbility( v, GetId(abilityId) )
            end
            abilityId = 'W016'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                UnitRemoveAbility( v, GetId(abilityId) )
            end
            abilityId = 'W017'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                UnitRemoveAbility( v, GetId(abilityId) )
            end
            abilityId = 'W018'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                UnitRemoveAbility( v, GetId(abilityId) )
            end
            abilityId = 'W019'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                UnitRemoveAbility( v, GetId(abilityId) )
            end
            abilityId = 'W020'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                UnitRemoveAbility( v, GetId(abilityId) )
            end
            abilityId = 'W021'
            lv = GetUnitAbilityLevel(v, GetId(abilityId))
            if(0 < lv) then
                UnitRemoveAbility( v, GetId(abilityId) )
            end
        end
	end
end