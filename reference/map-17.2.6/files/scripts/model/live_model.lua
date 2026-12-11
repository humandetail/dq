local I011_timer = {}
local I014_timer = {}
local I015_timer = {}
local I016_timer = {}
local I017_timer = {}
local I019_timer = {}
local I020_timer = {}

local Player_Vshop = {}

local Vshop_Price = {}

local Card_Flow_Shop = {
    {5, 'v008'},
    {13, 'v011'},
    {50, 'v006'},
    {90, 'v002','v013','v014','v016'},
    {100, 'v001','v004','v005','v007'},
    {120, 'v009','v010','v012','v003'}
}



Vshop0 = nil
Vshop1 = nil
Vshop2 = nil
Vshop3 = nil

local japi = require "jass.japi"
--卡片和一些属性相关加成
function LiveModel_Damage(realAtker,defUnit,damage)
    --DisplayTextToForce(GetPlayersAll(),damage)
    --削弱卡
    if(0 < GetUnitAbilityLevel(realAtker, GetId('J900')))then
        damage =  damage * 0.75
    end

    --奋战卡
    if(0 < GetUnitAbilityLevel(realAtker, GetId('J903')))then
        damage =  damage * 1.2
    end

    --物理伤害相关加减
    if(isPhyDamage(japi.EXGetEventDamageData(4))) then
        --浩劫卡
        if(0 < GetUnitAbilityLevel(realAtker, GetId('J901')))then
            damage =  damage * 0.6
        end
    end

    --法术伤害相关加减
    if(isMagicDamage(japi.EXGetEventDamageData(4))) then
        --枯萎卡
        if(0 < GetUnitAbilityLevel(realAtker, GetId('J902')))then
            damage =  damage * 0.7 
        end

    end

    --神圣伤害相关加减
    if(isRealDamage(japi.EXGetEventDamageData(4))) then

    end
    --DisplayTextToForce(GetPlayersAll(),"RETURN"..damage)
    return damage
end

local function ShopOpen_Action()
    local box_num_arr = {}
    local num_sum = 0
    for i, v in pairs(Card_Flow_Shop) do
        box_num_arr[#box_num_arr + 1] = v[1]
        num_sum = num_sum + v[1]
    end
    local flag_num = GetRandomInt(1, num_sum)
    local index = 0
    for i, v in pairs(box_num_arr) do
        if(flag_num <= v) then
            index = i
            break
        end
        flag_num = flag_num - v
    end
    local itemIDArr = Card_Flow_Shop[index]
    local itemID = itemIDArr[GetRandomInt(2, #itemIDArr)]
    return itemID
end

function Reset_Vshop_Handler(PlayerID)
    if(0 == PlayerID)then
        PingMinimap(-779,1250,5)
        Vshop_Price[1] = nil
        japi.EXSetItemDataString(GetId('i395'), 3, "此次购买需要花费0"..SetTextColor("金币。"))
    elseif(1 == PlayerID)then
        PingMinimap(1250,800,5)
        Vshop_Price[2] = nil
        japi.EXSetItemDataString(GetId('i396'), 3, "此次购买需要花费0"..SetTextColor("金币。"))
    elseif(2 == PlayerID)then
        PingMinimap(779,-1250,5)
        Vshop_Price[3] = nil
        japi.EXSetItemDataString(GetId('i397'), 3, "此次购买需要花费0"..SetTextColor("金币。"))
    elseif(3 == PlayerID)then
        PingMinimap(-1250,-827,5)
        Vshop_Price[4] = nil
        japi.EXSetItemDataString(GetId('i398'), 3, "此次购买需要花费0"..SetTextColor("金币。"))
    end
end

function Reset_Vshop()
	for i, v in pairs(Player_Index_Arr) do
		Reset_Vshop_Handler(v)
	end
end

local Vshop_Price_Arr = {0,1000,2000,4000,8000,16000,32000,50000,64000,64000,64000,64000,64000,64000,64000,64000,64000,100000,200000,300000,500000,1000000}
local function Item_Vshop_Buy( )
    local shop = GetSellingUnit()
	local unit = GetBuyingUnit()
    local player = GetOwningPlayer(unit)
    local playerID = GetPlayerId(player)
    local itemID = GetItemTypeId(GetSoldItem())
    if(itemID == GetId('i395') or itemID == GetId('i396') or itemID == GetId('i397') or itemID == GetId('i398'))then
        RemoveItem(GetSoldItem())
        if(nil == Vshop_Price[playerID + 1])then
            Vshop_Price[playerID + 1] = 1
        end

        local price = Vshop_Price_Arr[Vshop_Price[playerID + 1]]
        if(price > GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD))then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您太穷了，蟹蟹。|r")
            return
        end
        SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) - price)
        Vshop_Price[playerID + 1] = Vshop_Price[playerID + 1] + 1
        local itemIDs = ShopOpen_Action()
        UnitAddItem( unit, CreateItem(GetId(itemIDs), GetUnitX(unit), GetUnitY(unit)))

        price = Vshop_Price_Arr[Vshop_Price[playerID + 1]]
        local colorNum = 1
        if Vshop_Price[playerID + 1] > 9 then
            colorNum = 6
        elseif Vshop_Price[playerID + 1] > 6 then
            colorNum = 5
        elseif Vshop_Price[playerID + 1] > 4 then
            colorNum = 4
        elseif Vshop_Price[playerID + 1] > 2 then
            colorNum = 3
        elseif Vshop_Price[playerID + 1] > 1 then
            colorNum = 2
        end
        japi.EXSetItemDataString(itemID, 3, SetTextColor("此次购买需要花费",colorNum)..price..SetTextColor("金币。"))
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00您从娱乐商店中购买了一张卡片，下次购买需花费：|r"..price.."|cffffcc00金币。|r")
    end   
end

local function VshopTrrigger(shop )
	local trig = CreateTrigger()
	TriggerRegisterUnitEvent( trig, shop, EVENT_UNIT_SELL_ITEM )
    TriggerAddCondition(trig, Condition(Item_Vshop_Buy))
end

function Item_Vshop_Choose(shop, player)
	if(shop == Vshop0 or shop == Vshop1 or shop == Vshop2 or shop == Vshop3) then
		if(GetLocalPlayer() == player) then
            ClearSelection()
            local shop = Player_Vshop[GetPlayerId(player) + 1]
			SelectUnit(shop, true)
		end
    end
end

local function CreateShopLive(PlayerID)
    if 0 == PlayerID then
        Vshop0 = CreateUnit(Player(PLAYER_NEUTRAL_AGGRESSIVE), GetId('w023'), -779, 1250, 270)
        local Vshop_real_0 = CreateUnit(Player(PLAYER_NEUTRAL_AGGRESSIVE), GetId('w024'), -779, 1250, 270)
        VshopTrrigger(Vshop_real_0)  
        Player_Vshop[1] = Vshop_real_0
        AddItemToStock(Vshop_real_0,GetId("i395"),1,1)
    elseif 1 == PlayerID then
        Vshop1 = CreateUnit(Player(PLAYER_NEUTRAL_AGGRESSIVE), GetId('w023'), 1250, 800, 270)
        local Vshop_real_1 = CreateUnit(Player(PLAYER_NEUTRAL_AGGRESSIVE), GetId('w024'), 1250, 800, 270)
        VshopTrrigger(Vshop_real_1)
        Player_Vshop[2] = Vshop_real_1
        AddItemToStock(Vshop_real_1,GetId("i396"),1,1)
    elseif 2 == PlayerID then
        Vshop2 = CreateUnit(Player(PLAYER_NEUTRAL_AGGRESSIVE), GetId('w023'), 779, -1250, 270)
        local Vshop_real_2 = CreateUnit(Player(PLAYER_NEUTRAL_AGGRESSIVE), GetId('w024'), 779, -1250, 270)
        VshopTrrigger(Vshop_real_2)
        Player_Vshop[3] = Vshop_real_2
        AddItemToStock(Vshop_real_2,GetId("i397"),1,1)
    else 
        Vshop3 = CreateUnit(Player(PLAYER_NEUTRAL_AGGRESSIVE), GetId('w023'), -1250, -827, 270)
        local Vshop_real_3 = CreateUnit(Player(PLAYER_NEUTRAL_AGGRESSIVE), GetId('w024'), -1250, -827, 270)
        VshopTrrigger(Vshop_real_3)
        Player_Vshop[4] = Vshop_real_3
        AddItemToStock(Vshop_real_3,GetId("i398"),1,1)
    end
end

--创建商店
function LiveModel_Shop_Show()
    DisplayTextToAll("|cffffcc00卡片商店出现了！大家可以利用购买的卡片打击对手。|r", 10)
    for i,v in pairs(Player_Index_Arr) do
        CreateShopLive(v)
    end
    Reset_Vshop()
end

--以下是娱乐模式的一些逻辑

local ShengCunModel_Rank = {
    {0,"玩家1"},
    {0,"玩家2"},
    {0,"玩家3"},
    {0,"玩家4"},
  }
local allPlayerNum = 0
local rankNum = 0

local shengcunFlag1 = 1
local shengcunFlag2 = 10

local function Create_Rank_ShengCun()
    --记录下所有玩家数量
    allPlayerNum = GetArrRealLen(Player_Index_Arr)
    for i,v in ipairs(Player_Index_Arr) do
        ShengCunModel_Rank[v + 1][2] = GetPlayerNameStr(Player(v))
    end
end

local function ShengCun_Rank_Show()
    DisplayTextToAll("|cffffcc00本局吃鸡模式比赛结束：|r", 10)
--[[     local nameAndRankArr = {}
    for i,v in ipairs(ShengCunModel_Rank) do
        DisplayTextToAll("检测数值"..v, 10)
        if v > 0 then
            nameAndRankArr[#nameAndRankArr + 1] = {v,GetPlayerNameStr(Player(i))}
        end
    end ]]
    local EndOfRank
    table.sort( ShengCunModel_Rank, function(a,b) return a[1] > b[1] end )
    for i,v in pairs(ShengCunModel_Rank) do
        if(1 == i)then
            EndOfRank = "(大吉大利，今晚吃鸡)"
        elseif(2 == i)then
            EndOfRank = "(吃鸡屁股的少年)"
        else
            EndOfRank = ""
        end
        if v[1] > 0 then
            DisplayTextToAllAndPlay11("|cffffcc00NO." .. i .. "、|r" .. v[2] ..SetTextColor(EndOfRank,5), 10)
        end
    end
end

--type 1 是炸圈或者退出 ，type 2 是击杀roushan了
function ShengCun_Rank_Change(player,type)
    local playerId = GetPlayerId(player) + 1
    if 0 == ShengCunModel_Rank[playerId][1] then
        if 1 == type then
            DisplayTimedTextToPlayer(player, 0, 0, 5, "|cffffcc00您坚持到了自己的极限，获得了第|r"..(allPlayerNum - rankNum).."|cffffcc00名。|r" )
            ShengCunModel_Rank[playerId][1] = shengcunFlag1
            shengcunFlag1 = shengcunFlag1 + 1
            rankNum = rankNum + 1
            --每次有玩家死亡就会立即刷新生存商店。
            if(15 <= cur_monLv)then
                DisplayTextToAll("|cffffcc00一位玩家惨遭血祭，卡片商店重置价格！！！|r", 10)
                Reset_Vshop()
            end
        elseif 2 == type then
            DisplayTimedTextToPlayer(player, 0, 0, 5, "|cffffcc00您击杀了roshan，获得了第|r"..(11 - shengcunFlag2).."|cffffcc00名。|r" )
            ShengCunModel_Rank[playerId][1] = shengcunFlag2
            shengcunFlag2 = shengcunFlag2 - 1
            rankNum = rankNum + 1
           -- DisplayTextToAll(ShengCunModel_Rank[playerId].."|cffffcc00本局吃鸡模式比赛结束：|r"..playerId, 10)
        end
        --比赛结束 出排名公告，给奖励积分或者让比赛结束都走这。
        if allPlayerNum - 1 <= rankNum then
            for i,v in pairs(Player_Index_Arr) do
                if 0 == ShengCunModel_Rank[v + 1][1] then
                    ShengCunModel_Rank[v + 1][1] = shengcunFlag2
                    break
                end
            end
            --出排名公告
            ShengCun_Rank_Show()
            local timer = CreateTimer()
            TimerStart(timer, 5, false, VictoryHandler)
        end
    end
end

local exchange_shop_dialg = {}
local exchange_shop_timer
local openshop = 0
local closeshop = 0
local function exchange_shop_Choose_1( )
    openshop = openshop + 1
end

local function exchange_shop_Choose_2( )
    closeshop = closeshop + 1
end

local function ChooseTimeOver()
    DestroyTimer(GetExpiredTimer())
    for i, v in pairs(exchange_shop_dialg) do
        if(nil ~= exchange_shop_dialg[i]) then
            DialogDisplay(Player(i - 1), exchange_shop_dialg[i], false)
            DialogDestroy(exchange_shop_dialg[i])
        end
    end
    if(openshop >= closeshop)then
        DisplayTextToAll("|cffffcc00兑换商店投票结束，兑换商店开启。|r", 6)
        ShowUnit( Sshop1, true )
        ShowUnit( Sshop2, true )
        ShowUnit( Sshop3, true )
        ShowUnit( Wshop, true )
    else
        DisplayTextToAll("|cffffcc00兑换商店投票结束，兑换商店关闭。|r", 6)
    end
    if(nil == exchange_shop_timer) then
        return
    end
    DestroyTimerDialog(exchange_shop_timer)
    exchange_shop_timer = nil
end

local function hideSomeShop_Live()
    for i,v in pairs(Player_Index_Arr) do
        local dialog = DialogCreate()
        DialogSetMessage(dialog, "兑换商店选择")
        DisplayTextToPlayer(Player(v), 0, 0, "|cffffcc00请选择是否开启兑换商店|r")
        local trig = CreateTrigger()
        TriggerRegisterDialogButtonEvent(trig, DialogAddButton(dialog, "开启兑换商店", 81))
        TriggerAddAction(trig, exchange_shop_Choose_1)
        trig = CreateTrigger()
        TriggerRegisterDialogButtonEvent(trig, DialogAddButton(dialog, "关闭兑换商店", 82))
        TriggerAddAction(trig, exchange_shop_Choose_2)
        DialogDisplay(Player(v), dialog, true)
        exchange_shop_dialg[v + 1] = dialog
	end
	local timer = CreateTimer()
	exchange_shop_timer = CreateTimerDialog(timer)
	TimerDialogSetTitle(exchange_shop_timer, "选择时间")
	TimerDialogDisplay(exchange_shop_timer, true)
	TimerStart(timer, 10, false, ChooseTimeOver)
end

local function AllPlayerSetFight()
	for i, v in pairs(Player_Index_Arr) do
		PlayerSetOneFight(v)
	end
end

--吃鸡模式
function Live_model_Choose()
    GAME_ENDLESS_TYPE = 3
    DisplayTextToAll("|cffffcc00主机选择了|r|cffEE7621吃鸡模式|r|cffffcc00活下来，最先击杀roushan的即为赢家！！！|r", 8)
    DisplayTextToAll("1、|cffffcc00开局的英雄选择卡片相同。", 8)
    DisplayTextToAll("2、|cffffcc00游戏中会掉落不同的卡片，合理利用卡片效果来战胜对手。", 8)
    DisplayTextToAll("3、|cffffcc0020波之后你的英雄会随机出现在敌人的场上，每个占2个上限。", 8)
    DisplayTextToAll("4、|cffffcc0015波之后会在能量圈附近出现卡片商店，每个玩家被淘汰的时候都会重置所有人的卡片商店价格。|r", 8)
    DisplayTextToAll("5、|cffffcc00胜利者可以获得场上所有人的积分。|r", 8)
    DisplayTextToAll("6、|cffffcc0020波以后每5波都会自动透支1点。|r", 8)
	ChooseLvHandler()
    --吃鸡模式积分商店投票
    ShowUnit( Sshop1, false )
    ShowUnit( Sshop2, false )
    ShowUnit( Sshop3, false )
    ShowUnit( Wshop, false )
    hideSomeShop_Live()
    --确定开局卡片英雄
	Create_JingSu_Hero()
	--锁定所有交易道具
	AllPlayerSetFight()
    --生成rank信息
    Create_Rank_ShengCun()
    --创建卡片UI
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 320 )
end

--出怪逻辑
local LiveModel_number = {}
local LiveModel_timer = {}
local LiveModel_Enemy = {}
local LiveModel_BOSS_List = {}

local function LiveModel_end(timer)
    local index = IsInTable(timer, LiveModel_timer)
    DestroyTimer(timer)
    LiveModel_number[index] = nil
    LiveModel_timer[index] = nil
    LiveModel_Enemy[index] = nil
end

local function LiveModel_start()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,LiveModel_timer)

    local position1 = pos_arr_monster_start[index - 1]
    local position2 = GetRectCenter(pos_arr_monster_path[index - 1])
    
    if(nil == LiveModel_BOSS_List or 0 == #LiveModel_BOSS_List )then
        LiveModel_end(timer)
        return
    end

    local MonHeroList = LiveModel_BOSS_List[LiveModel_Enemy[index]]
    if(nil == MonHeroList or 0 == #MonHeroList )then
        LiveModel_end(timer)
        return
    end

    local hero = MonHeroList[LiveModel_number[index]]
    local heroSTR = GetHeroStr(hero,true)
    local heroAGI = GetHeroAgi(hero,true)
    local heroINT = GetHeroInt(hero,true)

    local heroAll = heroSTR + heroAGI + heroINT
    local addLifeAndMana = heroAll * 100

        
    local monster = CreateUnitAtLoc(Player(11), GetUnitTypeId(hero), position1, 0)
    UnitRemoveAbility(monster, GetId('Avul'))

    local lvFlg = GetGameLvFlag()
    SetUnitState( monster, UNIT_STATE_MAX_MANA, GetUnitState(monster, UNIT_STATE_MAX_MANA) * lvFlg)
    SetUnitState( monster, UNIT_STATE_MANA,     GetUnitState(monster, UNIT_STATE_MAX_MANA))
    --透支点
    local touZhi_Num =  (J100_Get_Monster_Addition(index) - 1 )/2 + 1
    local Damage_Reduce_Lv = J100_Get_Monster_Damage_Reduce(index)

    if(Damage_Reduce_Lv > 0) then
        UnitAddAbility(monster,GetId("T202"))
        UnitMakeAbilityPermanent( monster, true, GetId("T202"))
        SetUnitAbilityLevel(monster, GetId("T202"),math.floor(Damage_Reduce_Lv/3))
        SetUnitState( monster, ConvertUnitState(0x20), GetUnitState(monster, ConvertUnitState(0x20)) * (1 + J100_Get_Monster_HuJia_Add(index)/2))
    end
    SetUnitState( monster, UNIT_STATE_MAX_LIFE, (GetUnitState(monster, UNIT_STATE_MAX_LIFE) + addLifeAndMana) * lvFlg * touZhi_Num )
    SetUnitState( monster, UNIT_STATE_LIFE,     GetUnitState(monster, UNIT_STATE_MAX_LIFE))

    SetUnitUserData(monster, tonumber("10050" .. index - 1))
    RemoveGuardPosition(monster)
    CreateDamageTrig(monster, index - 1)
    IssuePointOrderLoc(monster, "move", position2)
    RemoveLocation(position2)
    UnitSetUsesAltIcon(monster, true)
    monster = nil

    if(LiveModel_number[index] >= #MonHeroList )then
        LiveModel_end(timer)
        return
    end
    LiveModel_number[index] = LiveModel_number[index] + 1
end

local function LiveModel_init_BOSS(playerID)
    local timer = CreateTimer()
    TimerStart(timer, 1, true, LiveModel_start)
    LiveModel_timer[playerID + 1] = timer
    LiveModel_number[playerID + 1] = 1
end

--[[ local function LiveListCreate(playerID)
    local tempList = {}
    DisplayTextToForce(GetPlayersAll(),"第"..playerID.."次存")
    for i,v in pairs(Player_Index_Arr) do
        if playerID ~= v and -1 == IsInTable(v, LiveModel_Enemy) then
            DisplayTextToForce(GetPlayersAll(),"存了"..v)
            tempList[#tempList + 1] = v
        end
    end
    return tempList
end ]]

local function Live_Mon_Create(playerIndex)
    local MonIndex = playerIndex
    --DisplayTextToForce(GetPlayersAll(),"第"..playerID.."次存")
    for i = playerIndex, 4, 1 do
        if i ~= playerIndex and nil ~= Player_Index_Arr[i] then
            MonIndex = i
            return MonIndex
        end
    end

    for i = 1, playerIndex - 1, 1 do
        if i ~= playerIndex and nil ~= Player_Index_Arr[i] then
            MonIndex = i
            return MonIndex
        end
    end
    return MonIndex
end

--显示出怪
function LiveModel_Monster_Show()
    LiveModel_BOSS_List = {}
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local defUnit
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if(nil == defUnit)then break end
        GroupRemoveUnit(unitG, defUnit)
        if( IsUnitType(defUnit, UNIT_TYPE_HERO) and 0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and false == IsUnitOwnedByPlayer(defUnit, Player(11)) and false == IsWorker(defUnit) and false == IsBOX(defUnit)) then
            if(IsUnitOwnedByPlayer(defUnit, Player(0)))then
                if(nil == LiveModel_BOSS_List[1])then
                    LiveModel_BOSS_List[1] = {}
                end
                LiveModel_BOSS_List[1][#LiveModel_BOSS_List[1] + 1] = defUnit
            elseif(IsUnitOwnedByPlayer(defUnit, Player(1)))then
                if(nil == LiveModel_BOSS_List[2])then
                    LiveModel_BOSS_List[2] = {}
                end
                LiveModel_BOSS_List[2][#LiveModel_BOSS_List[2] + 1] = defUnit
            elseif(IsUnitOwnedByPlayer(defUnit, Player(2)))then
                if(nil == LiveModel_BOSS_List[3])then
                    LiveModel_BOSS_List[3] = {}
                end
                LiveModel_BOSS_List[3][#LiveModel_BOSS_List[3] + 1] = defUnit
            elseif(IsUnitOwnedByPlayer(defUnit, Player(3)))then
                if(nil == LiveModel_BOSS_List[4])then
                    LiveModel_BOSS_List[4] = {}
                end
                LiveModel_BOSS_List[4][#LiveModel_BOSS_List[4] + 1] = defUnit
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    --确定对阵数组
    LiveModel_Enemy = {}
    for i, v in pairs(Player_Index_Arr) do
        LiveModel_Enemy[i] = Live_Mon_Create(i)
        LiveModel_init_BOSS(v)
    end
end

--掉卡逻辑
local card = {
    {3, 'v008'},
    {25, 'v011','v015'},
    {50, 'v006'},
    {90, 'v002','v013','v014','v016'},
    {100, 'v001','v004','v005','v007'},
    {120, 'v009','v010','v012','v003'}
}

local function card_drop()
    local box_num = {}
    local num_sum = 0
    for i, v in pairs(card) do
        box_num[#box_num + 1] = v[1]
        num_sum = num_sum + v[1]
    end
    local flag_num = GetRandomInt(1, num_sum)
    local index = 0
    for i, v in pairs(box_num) do
        if(flag_num <= v) then
            index = i
            break
        end
        flag_num = flag_num - v
    end
    local itemIDArr = card[index]
    local itemID = itemIDArr[GetRandomInt(2, #itemIDArr)]
    return itemID
end

function entertainment_card_drop(realAtker,deathUnit)
    if 3 ~= GAME_ENDLESS_TYPE then
        return
    end
    local Stochastic = GetRandomInt(1,500)
    local numberDrop = 1
    if cur_monLv > 50 then
        numberDrop = 5
    elseif cur_monLv > 40 then
        numberDrop = 4
    elseif cur_monLv > 30 then
        numberDrop = 3
    elseif cur_monLv > 15 then
        numberDrop = 2
    end

    if(Stochastic > numberDrop)then
        return
    end
    local player = GetOwningPlayer(realAtker) 
    local itemID = card_drop()
    local item = CreateItem(GetId(itemID), GetUnitX(deathUnit), GetUnitY(deathUnit)) 
    local itemList = {}
    if(Player(0) == player) then
        itemList = ItemLock_ALL[1]
    elseif(Player(1) == player) then
        itemList = ItemLock_ALL[2]
    elseif(Player(2) == player) then
        itemList = ItemLock_ALL[3]
    elseif(Player(3) == player) then
        itemList = ItemLock_ALL[4]
    end
    if nil ~= itemList then
        AddArrAny(itemList, item)
    end
end

--削弱卡
local function I011_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,I011_timer)
    local unit = Tower_ALL[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    UnitRemoveAbility( unit, GetId('J900'))
    I011_timer[index] = nil
end

function I011_Action(unit)
    local Ownplayer = GetOwningPlayer(unit)
    local playerID = GetPlayerId(Ownplayer)

    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local defUnit
    local index
    local defplayerID 
    local timer
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if(nil == defUnit)then break end
        GroupRemoveUnit(unitG, defUnit)
        if( Ownplayer ~= GetOwningPlayer(defUnit) and false == IsUnitOwnedByPlayer(defUnit, Player(11))  and 0 < GetUnitState(defUnit,UNIT_STATE_LIFE)  and IsUnitType(defUnit, UNIT_TYPE_HERO)) then
            defplayerID = GetPlayerId(GetOwningPlayer(defUnit))
            if false == IsHuDunCard(defplayerID) then
                UnitAddAbility(defUnit, GetId('J900'))
                UnitMakeAbilityPermanent( defUnit, true, GetId('J900') )
                index = GetUnitUserData(defUnit)
                timer = I011_timer[index]
                if nil ~= timer then
                    DestroyTimer(timer)
                end
                timer = CreateTimer()
                TimerStart(timer, 180, false, I011_end)
                I011_timer[index] = timer
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    for i,v in pairs(Player_Index_Arr) do
        if v ~= playerID then
            ShowCardEff(playerID,v,'v001')
        end
    end
end
--陷害卡
function I012_Action(unit,defUnit)
    local Ownplayer = GetOwningPlayer(unit)
    local Enemyplayer = GetOwningPlayer(defUnit)
    local playerID = GetPlayerId(Enemyplayer)
    if IsHuDunCard(playerID) then
        DisplayTextToPlayer(Ownplayer, 0, 0, "|cffEE7621陷害卡未能奏效，鸡贼的他事先使用了护盾卡。|r")
        return
    end
    local gold = GetPlayerState(Enemyplayer, PLAYER_STATE_RESOURCE_GOLD) - 10000
    if(0 > gold)then
        gold = 0
    end
    SetPlayerState( Enemyplayer, PLAYER_STATE_RESOURCE_GOLD, gold)
    ShowCardEff(GetPlayerId(Ownplayer),playerID,'v002')
end
--偷窃卡
function I013_Action(unit,defUnit)
    local Ownplayer = GetOwningPlayer(unit)
    local Enemyplayer = GetOwningPlayer(defUnit)
    local playerID = GetPlayerId(Enemyplayer)
    if IsHuDunCard(playerID) then
        DisplayTextToPlayer(Ownplayer, 0, 0, "|cffEE7621使用失败，鸡贼的他事先使用了护盾卡。|r")
        return
    end
    local money
    local gold = GetPlayerState(Enemyplayer, PLAYER_STATE_RESOURCE_GOLD) - 2000
    if(0 > gold)then
        gold = 0
        money = GetPlayerState(Enemyplayer, PLAYER_STATE_RESOURCE_GOLD)
    else
        money = 2000
    end
    SetPlayerState( Enemyplayer, PLAYER_STATE_RESOURCE_GOLD, gold)
    SetPlayerState( Ownplayer, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Ownplayer, PLAYER_STATE_RESOURCE_GOLD) + money)
    ShowCardEff(GetPlayerId(Ownplayer),playerID,'v003')
end
--浩劫卡
local function I014_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,I014_timer)
    local unit = Tower_ALL[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    UnitRemoveAbility( unit, GetId('J901'))
    I014_timer[index] = nil
end

function I014_Action(unit)
    local Ownplayer = GetOwningPlayer(unit)
    local playerID = GetPlayerId(Ownplayer)

    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local defUnit
    local index
    local timer
    local defplayerID
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if(nil == defUnit)then break end
        GroupRemoveUnit(unitG, defUnit)
        if( false == IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit,UNIT_STATE_LIFE)) then
            defplayerID = GetPlayerId(GetOwningPlayer(defUnit))
            if false == IsHuDunCard(defplayerID) then
                UnitAddAbility(defUnit, GetId('J901'))
                UnitMakeAbilityPermanent( defUnit, true, GetId('J901') )
                index = GetUnitUserData(defUnit)
                timer = I014_timer[index]
                if nil ~= timer then
                    DestroyTimer(timer)
                end
                timer = CreateTimer()
                TimerStart(timer, 120, false, I014_end)
                I014_timer[index] = timer
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    for i,v in pairs(Player_Index_Arr) do
        ShowCardEff(playerID,v,'v004')
    end
end
--枯萎卡
local function I015_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,I015_timer)
    local unit = Tower_ALL[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    UnitRemoveAbility( unit, GetId('J902'))
    I015_timer[index] = nil
end

function I015_Action(unit)
    local Ownplayer = GetOwningPlayer(unit)
    local playerID = GetPlayerId(Ownplayer)

    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local defUnit
    local index
    local defplayerID
    local timer
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if(nil == defUnit)then break end
        GroupRemoveUnit(unitG, defUnit)
        if( false == IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit,UNIT_STATE_LIFE)) then
            defplayerID = GetPlayerId(GetOwningPlayer(defUnit))
            if false == IsHuDunCard(defplayerID) then
                UnitAddAbility(defUnit, GetId('J902'))
                UnitMakeAbilityPermanent( defUnit, true, GetId('J902') )
                index = GetUnitUserData(defUnit)
                timer = I015_timer[index]
                if nil ~= timer then
                    DestroyTimer(timer)
                end
                timer = CreateTimer()
                TimerStart(timer, 180, false, I015_end)
                I015_timer[index] = timer
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    for i,v in pairs(Player_Index_Arr) do
        ShowCardEff(playerID,v,'v005')
    end
end

--护盾卡  是否处于护盾卡保护中
function IsHuDunCard(playerID)
    if(nil ~= I016_timer[playerID + 1])then
        return true
    end
    return false
end

local function I016_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,I016_timer)
    if nil ~= timer then
        DestroyTimer(timer)
    end
    I016_timer[index] = nil
end

function I016_Action(unit)
    local Ownplayer = GetOwningPlayer(unit)
    local playerID = GetPlayerId(Ownplayer)
    local timer = I016_timer[playerID + 1]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 60, false, I016_end)
    I016_timer[playerID + 1] = timer
    ShowCardEff(playerID,playerID,'v006')
end
--奋战卡
local function I017_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,I017_timer)
    local unit = Tower_ALL[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    UnitRemoveAbility( unit, GetId('J903'))
    I017_timer[index] = nil
end

function I017_Action(unit)
    local Ownplayer = GetOwningPlayer(unit)
    local playerID = GetPlayerId(Ownplayer)

    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local defUnit
    local index
    local timer
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if(nil == defUnit)then break end
        GroupRemoveUnit(unitG, defUnit)
        if( Ownplayer == GetOwningPlayer(defUnit) and false == IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit,UNIT_STATE_LIFE)) then
            UnitAddAbility(defUnit, GetId('J903'))
            UnitMakeAbilityPermanent( defUnit, true, GetId('J903') )
            index = GetUnitUserData(defUnit)
            timer = I017_timer[index]
            if nil ~= timer then
                DestroyTimer(timer)
            end
            timer = CreateTimer()
            TimerStart(timer, 120, false, I017_end)
            I017_timer[index] = timer
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    ShowCardEff(playerID,playerID,'v007')
end
--赦令卡
function I018_Action(unit)
    local player = GetOwningPlayer(unit)
    DisplayTextToAll("|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00使用了|r|cff00F5FF赦令|r|cffffcc00，圈内的怪物全部被清除！|r", 5)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local defUnit
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, defUnit)
        if( GetUnitTypeId(defUnit) ~= GetId('mBOS') and
            GetUnitTypeId(defUnit) ~= GetId('m999') and 
            GetUnitTypeId(defUnit) ~= GetId('m998') and
            GetUnitState(defUnit,UNIT_STATE_LIFE) > 0 and
            IsUnitOwnedByPlayer(defUnit, Player(11)) and
            false == IsShopBoss(defUnit)
        ) then
            KillUnit(defUnit)
        end
        if (nil == defUnit) then break end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end
--铠甲卡
local function I019_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,I019_timer)
    if nil ~= timer then
        DestroyTimer(timer)
    end
    local I019_Monser = {}
    if(1 == index) then
        I019_Monser = Mon_Mode1_0
    elseif(2 == index) then
        I019_Monser = Mon_Mode1_1
    elseif(3 == index) then
        I019_Monser = Mon_Mode1_2
    elseif(4 == index) then
        I019_Monser = Mon_Mode1_3
    end
    for i,v in pairs(I019_Monser)do
        UnitRemoveAbility( v, GetId('J904'))
    end
    I019_timer[index] = nil
end

local function I019_Add_J904(Mon_Arr)
    for i,v in pairs(Mon_Arr) do
        UnitAddAbility(v, GetId('J904'))
        UnitMakeAbilityPermanent( v, true, GetId('J904') )
    end
end

function I019_Action(unit)
    local Ownplayer = GetOwningPlayer(unit)
    local playerID = GetPlayerId(Ownplayer)
    local I019_Monser = {}
    for i,v in pairs(Player_Index_Arr) do
        if(v ~= playerID)then
            I019_Monser = {}
            if(0 == v) then
                I019_Monser = Mon_Mode1_0
            elseif(1 == v) then
                I019_Monser = Mon_Mode1_1
            elseif(2 == v) then
                I019_Monser = Mon_Mode1_2
            elseif(3 == v) then
                I019_Monser = Mon_Mode1_3
            end
            local timer = I019_timer[v + 1]
            if nil ~= timer then
                DestroyTimer(timer)
            end
            I019_Add_J904(I019_Monser)
            timer = CreateTimer()
            TimerStart(timer, 120, false, I019_end)
            I019_timer[v + 1] = timer
            ShowCardEff(playerID,v,'v009')
        end
    end
end
--加速卡
local function I020_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,I020_timer)
    if nil ~= timer then
        DestroyTimer(timer)
    end
    local I020_Monser = {}
    if(1 == index) then
        I020_Monser = Mon_Mode1_0
    elseif(2 == index) then
        I020_Monser = Mon_Mode1_1
    elseif(3 == index) then
        I020_Monser = Mon_Mode1_2
    elseif(4 == index) then
        I020_Monser = Mon_Mode1_3
    end
    for i,v in pairs(I020_Monser)do
        UnitRemoveAbility( v, GetId('J905'))
    end
    I020_timer[index] = nil
end

local function I020_Add_J905(Mon_Arr)
    for i,v in pairs(Mon_Arr) do
        UnitAddAbility(v, GetId('J905'))
        UnitMakeAbilityPermanent( v, true, GetId('J905') )
    end
end

function I020_Action(unit)
    local Ownplayer = GetOwningPlayer(unit)
    local playerID = GetPlayerId(Ownplayer)
    local I020_Monser = {}
    for i,v in pairs(Player_Index_Arr) do
        if(v ~= playerID)then
            I020_Monser = {}
            if(0 == v) then
                I020_Monser = Mon_Mode1_0
            elseif(1 == v) then
                I020_Monser = Mon_Mode1_1
            elseif(2 == v) then
                I020_Monser = Mon_Mode1_2
            elseif(3 == v) then
                I020_Monser = Mon_Mode1_3
            end
            local timer = I020_timer[v + 1]
            if nil ~= timer then
                DestroyTimer(timer)
            end
            I020_Add_J905(I020_Monser)
            timer = CreateTimer()
            TimerStart(timer, 120, false, I020_end)
            I020_timer[v + 1] = timer
            ShowCardEff(playerID,v,'v010')
        end
    end
end

--毁灭卡
function I021_Action(unit)
    local Ownplayer = GetOwningPlayer(unit)
    local playerID = GetPlayerId(Ownplayer)
    local I021_unit = {}
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local defUnit
    local reaDefUnit
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if GetUnitState(defUnit,UNIT_STATE_LIFE) > 0 and false == IsWorker(defUnit) and false == IsBOX(defUnit) and false == IsUnitOwnedByPlayer(defUnit, Player(11)) then
            reaDefUnit = Tower_ALL[GetUnitUserData(defUnit)]
            if -1 == IsInTable(reaDefUnit, I021_unit) then
                AddArrAny(I021_unit, reaDefUnit) 
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    if(0 == #I021_unit)then
        return
    end
    local number = GetRandomInt(1, #I021_unit)
    local Enemyplayer = GetOwningPlayer(I021_unit[number])
    local defPlayerID = GetPlayerId(Enemyplayer)
    if false == IsHuDunCard(defPlayerID) then
        local cardname = GetUnitName(I021_unit[number])
        DisplayTextToAll("|cffffcc00玩家|r" .. GetPlayerNameStr(Ownplayer) .. "|cffffcc00使用了|r|cff00F5FF毁灭|r|cffffcc00，玩家|r".. GetPlayerNameStr(Enemyplayer) .."|cffffcc00的|r"..cardname.."|cffffcc00被拆除。|r", 5)
        N000_Action(I021_unit[number])
    end
    ShowCardEff(playerID,defPlayerID,'v011')
end

--灭法卡
function I022_Action(unit,defUnit)
    local Ownplayer = GetOwningPlayer(unit)
    local Enemyplayer = GetOwningPlayer(defUnit)
    local playerID = GetPlayerId(Enemyplayer)
    if IsHuDunCard(playerID) then
        DisplayTextToPlayer(Ownplayer, 0, 0, "|cffEE7621灭法卡未能奏效，鸡贼的他事先使用了护盾卡。|r")
        return
    end
    local addMANA = GetUnitState(defUnit, UNIT_STATE_MANA) - 10000
    if(0 > addMANA)then
        addMANA = 0
    end
    SetUnitState( defUnit, UNIT_STATE_MANA, addMANA)
    ShowCardEff(GetPlayerId(Ownplayer),playerID,'v012')
end

--军械卡
local I023_ordnance = {
    {5, 'i137','i149','i158','i173','i279','i181','i180','i196'},
    {8, 'i003'},
    {30, 'i501','i502','i503','i504'},
    {60, 'i123','i132','i134','i138','i141','i145','i153','i155','i161','i177','i184','i188','i202','i209','i220','i217','i215','i005','i327','i263'}
}

local function I023_ordnance_drop()
    local box_num = {}
    local num_sum = 0
    for i, v in pairs(I023_ordnance) do
        box_num[#box_num + 1] = v[1]
        num_sum = num_sum + v[1]
    end
    local flag_num = GetRandomInt(1, num_sum)
    local index = 0
    for i, v in pairs(box_num) do
        if(flag_num <= v) then
            index = i
            break
        end
        flag_num = flag_num - v
    end
    local itemIDArr = I023_ordnance[index]
    local itemID = itemIDArr[GetRandomInt(2, #itemIDArr)]
    return itemID
end

function I023_Action(unit)
    local player = GetOwningPlayer(unit)
    local playerID = GetPlayerId(player)
    local itemID = I023_ordnance_drop()
    UnitAddItem( unit, CreateItem(GetId(itemID), GetUnitX(unit), GetUnitY(unit)) )
    ShowCardEff(playerID,playerID,'v013')
end

--避祸卡
local I024_ability = {"J900","J901","J902"}

function I024_Action(unit)
    local Ownplayer = GetOwningPlayer(unit)
    local playerID = GetPlayerId(Ownplayer)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local defUnit
    local index
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if(nil == defUnit)then break end
        GroupRemoveUnit(unitG, defUnit)
        if( Ownplayer == GetOwningPlayer(defUnit) and false == IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit,UNIT_STATE_LIFE)) then
            for i, v in pairs(I024_ability) do
                if(GetUnitAbilityLevel(defUnit, GetId(v)) > 0) then
                    UnitRemoveAbility( defUnit, GetId(v))
                    break
                end
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    ShowCardEff(playerID,playerID,'v014')
end

--补货卡
function I025_Action(unit)
    local Ownplayer = GetOwningPlayer(unit)
    local playerID = GetPlayerId(Ownplayer)
    Reset_Vshop_Handler(playerID)
    ShowCardEff(playerID,playerID,'v015')
end

--破产卡
function I026_Action(unit,defUnit)
    local Ownplayer = GetOwningPlayer(unit)
    local Enemyplayer = GetOwningPlayer(defUnit)
    local playerID = GetPlayerId(Enemyplayer)
    if IsHuDunCard(playerID) then
        DisplayTextToPlayer(Ownplayer, 0, 0, "|cffEE7621使用失败，鸡贼的他事先使用了护盾卡。|r")
        return
    end
    local gold = math.floor(GetPlayerState(Enemyplayer, PLAYER_STATE_RESOURCE_GOLD) * 0.65)
    SetPlayerState( Enemyplayer, PLAYER_STATE_RESOURCE_GOLD, gold)
    ShowCardEff(GetPlayerId(Ownplayer),playerID,'v016')
end

--判断是buff是否增益    写在里面的都不是增益卡
local debuffItem = {GetId("v001"),GetId("v002"),GetId("v003"),GetId("v004"),GetId("v005"),GetId("v009"),GetId("v010"),GetId("v011"),GetId("v012"),GetId("v016")}
local function getBuffTypeToItem( item )
    if(nil == item or -1 == IsInTable(GetId(item), debuffItem)) then
        return true
    else
        return false
    end
end

--UI特效             使用的人,生效者，哪个道具
function ShowCardEff(playerID,defPlayerID,item)
    local Player_Count = 0
    local TYPE = 0
    if 0 == defPlayerID then
        TYPE = Jglobals.Card_Info_Eff_0
    elseif 1 == defPlayerID then
        TYPE = Jglobals.Card_Info_Eff_1
    elseif 2 == defPlayerID then
        TYPE = Jglobals.Card_Info_Eff_2
    else
        TYPE = Jglobals.Card_Info_Eff_3
    end
    local itemName = Get_ItemData_By_ID(GetId(item),"Name")
    local text = ""
    local colorNum = 2
    local typeText = SetTextColor("增益道具卡",2)
    if false == getBuffTypeToItem( item ) then
        colorNum = 6
        typeText = SetTextColor("减益道具卡",6)
        if IsHuDunCard(defPlayerID) then
            return
        end
    end

    --如果使用者和被使用者是一个人，那么就是对自己使用
    if playerID == defPlayerID then
        text = SetTextColor("你对自己使用了-")..typeText..SetTextColor("<")..SetTextColor(itemName)..SetTextColor(">")
    else
        text = GetPlayerNameStr(Player(playerID))..SetTextColor("对你使用了-")..typeText..SetTextColor("<")..SetTextColor(itemName)..SetTextColor(">")
    end
    SaveInteger(Jglobals.HSTB, TYPE, 1, GetId(item))
    SaveStr(Jglobals.HSTB, TYPE, 2, text)
    Player_Count = 316 + defPlayerID
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, Player_Count )
end

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--RN大乱斗模式
function yule_mode_Choose_1()
    GAME_ENDLESS_TYPE = 4
    DisplayTextToAll("|cffffcc00主机选择了|r|cffEE7621RN大乱斗模式！！！|r", 8)
    DisplayTextToAll("1、|cffffcc00游戏中R卡及N卡获得史诗级加强，其他卡史诗级削弱。|r", 8)
    DisplayTextToAll("2、|cffffcc00游戏中R卡及N卡可以佩戴所有装备。|r", 8)
    DisplayTextToAll("3、|cffffcc00快乐的享受RN卡无敌带来的乐趣吧！！！|r", 8)
    ChooseLvHandler()
end
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------