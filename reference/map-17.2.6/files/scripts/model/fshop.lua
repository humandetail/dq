local japi = require "jass.japi"
local Flow_Shop = {
    {25, 'i305'},  --圣剑
    {50, 'i311'},  --神杖
    {60, 'i321'},  --兜帽
    {70, 'i315','i414'},  --四级钥匙  知识之书
    --{100, 'i414','i303','i317','i323','i324'}
    {100, 'i456','i458','i460'}, --碎星、炎阳、深渊
    {140,'i303','i317','i323','i324',"i331",'i333'} --  群星  斩敌  遗物  雪落  魔焰  永恒
}
--比赛专用  31波和51波刷新全商城逻辑
local Match_Flow_Shop = {'i305','i311','i321','i303','i317','i323','i324','i315','i331','i333','i321'}

local Now_Item = {}
local Now_Item_0 = {}
local Now_Item_1 = {}
local Now_Item_2 = {}
local Now_Item_3 = {}
local Now_Item_List = {Now_Item_0, Now_Item_1, Now_Item_2, Now_Item_3}

local FrequencyT = {0,0,0,0}
--这是每个人的最大次数
local FrequencyMax = {1,1,1,1}
--道具刷新指令的额外次数
local ItemFrequencyNum = {0,0,0,0}

local function changeFrequency(PlayerID)
    local MaxUseNum = 0
    local NowUseNum = 0
    local ExtraUseNum = 0
    local shop
    --吃鸡模式
    shop = Player_FShop[PlayerID + 1]
    MaxUseNum = FrequencyMax[PlayerID + 1]
    NowUseNum = FrequencyT[PlayerID + 1]
    ExtraUseNum = ItemFrequencyNum[PlayerID + 1]
--[[     if 1 == GAME_ENDLESS_TYPE or 3 == GAME_ENDLESS_TYPE or 4 == GAME_ENDLESS_TYPE or 5 == GAME_ENDLESS_TYPE then
        shop = Player_FShop[PlayerID + 1]
        MaxUseNum = FrequencyMax[PlayerID + 1]
        NowUseNum = FrequencyT[PlayerID + 1]
    elseif 2 == GAME_ENDLESS_TYPE then
        shop = Fshop
        for i, v in pairs(Player_Index_Arr) do
            MaxUseNum = MaxUseNum + FrequencyMax[i] 
            NowUseNum = NowUseNum + FrequencyT[i]
        end
    end ]]
    --次数
    if(NowUseNum >= MaxUseNum + ExtraUseNum) then
        RemoveItemFromStock(shop, GetId("i399"))
        UnitAddAbility(shop, GetId('S717'))
        UnitMakeAbilityPermanent( shop, true, GetId("S717"))
    else
        UnitRemoveAbility( shop,GetId('S717'))
        AddItemToStock(shop,GetId("i399"),1,1)
    end
end

function FshopHasZanZhu()
    for i, v in pairs(Player_Index_Arr) do
        if CheckPlayerHasZanZhu(v) then
            FrequencyMax[v + 1] = FrequencyMax[v + 1] + 1
        end
    end
end

function UpdateFrequencyMax(PlayerID)
    FrequencyMax[PlayerID + 1] = FrequencyMax[PlayerID + 1] + 1
    changeFrequency(PlayerID)
end

function UpdateItemFrequencyNum(PlayerID, num)
    ItemFrequencyNum[PlayerID + 1] = num
    changeFrequency(PlayerID)
end

local function ShopOpen_Action(j)
    --比赛专用  31波和51波刷新全商城逻辑
    if(((31 == cur_monLv or 51 == cur_monLv) and 1 == Is_Match_Mode) or 1 == Game_Mode) then
        return Match_Flow_Shop[j]
    end
    local unit = GetManipulatingUnit()
    local box_num_arr = {}
    local num_sum = 0
    for i, v in pairs(Flow_Shop) do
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
    local itemIDArr = Flow_Shop[index]
    local itemID = itemIDArr[GetRandomInt(2, #itemIDArr)]
    return itemID
end

function Add_Flow_Shop()
    AddArrAny(Flow_Shop[2],'i235')
end

local function Fshop_Hide()
    DestroyTimer(GetExpiredTimer())
    ShowUnit( Fshop, false )
    ShowUnit( JiFenItemshop, false )
    ShowUnit( JiFenItemshop2, false )
end

function Fshop_Last_Update()
    Reset_Fshop()
    local timer = CreateTimer()
	TimerStart(timer, 120, false, Fshop_Hide)
end

function Reset_Fshop_Handler(shop, mode, ItemArr,PlayerID)
    for i, v in pairs(ItemArr) do
        RemoveItemFromStock(shop, v[1])
        ItemArr[i] = nil
    end
    --ItemArr = {}
   -- DisplayTextToForce(GetPlayersAll(), "紫苑爆发"..damage)
   local MaxCount = 4
   local Sum = 11
   --比赛模式 刷新11件道具吧
   if(1 == mode and 0 == Is_Match_Mode and 1 ~= Game_Mode) then
        MaxCount = 4
        Sum = 7
   end
   local itemID
   local flag
    for j = 1, Sum, 1 do
        itemID = ShopOpen_Action(j)
        flag = false
        for i, v in pairs(ItemArr) do
            if(v[1] == GetId(itemID)) then
                flag = true
                if(v[2] < MaxCount) then
                    v[2] = v[2] + 1
                    AddItemToStock(shop,GetId(itemID),v[2],MaxCount)
                end
                break
            end
        end
        if(false == flag) then
            AddArrAny(ItemArr, {GetId(itemID), 1})
            AddItemToStock(shop,GetId(itemID),1,MaxCount)
        end       
    end

    changeFrequency(PlayerID)
end

function Reset_Fshop( )
    --发个信号
    PingMinimap(320,4353,5)
    for i, v in pairs(Player_Index_Arr) do
        Reset_Fshop_Handler(Player_FShop[v + 1], 1, Now_Item_List[v + 1],v)
    end
 --[[    if 1 == GAME_ENDLESS_TYPE or 3 == GAME_ENDLESS_TYPE or 4 == GAME_ENDLESS_TYPE or 5 == GAME_ENDLESS_TYPE then
        for i, v in pairs(Player_Index_Arr) do
            Reset_Fshop_Handler(Player_FShop[v + 1], 1, Now_Item_List[v + 1],v)
        end
    else
        Reset_Fshop_Handler(Fshop, 2, Now_Item, 0)
    end ]]
end

function Item_Fshop_Buy( )
    local tempArr = Now_Item_List[GetPlayerId(GetOwningPlayer(unit)) + 1]
   --[[  local tempArr = Now_Item
    if(1 == GAME_ENDLESS_TYPE or 3 == GAME_ENDLESS_TYPE or 4 == GAME_ENDLESS_TYPE or 5 == GAME_ENDLESS_TYPE) then
        tempArr = Now_Item_List[GetPlayerId(GetOwningPlayer(unit)) + 1]
    end ]]
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local player = GetOwningPlayer(unit)
    local itemID = GetItemTypeId(GetSoldItem())
    for i, v in pairs(tempArr) do
        if(v[1] == itemID) then
            v[2] = v[2] - 1
            --DisplayTextToForce(GetPlayersAll(), "紫苑爆发"..v[2])
            if(0 >= v[2]) then
                RemoveItemFromStock(shop, itemID)
                break
            end
        end
    end

    local PlayerID = GetPlayerId(GetOwningPlayer(unit))
    --刷新球碎片
--[[     FrequencyMax = 1
    if CheckPlayerHasZanZhu(PlayerID) then
        FrequencyMax = 2
    end ]]
    if(itemID == GetId('i399')) then
        RemoveItem(GetSoldItem())
        if FrequencyT[PlayerID + 1] < FrequencyMax[PlayerID + 1] then
            FrequencyT[PlayerID + 1] = FrequencyT[PlayerID + 1] + 1
            Item_Reset_Fshop(PlayerID)
            DisplayTimedTextToPlayer(player, 0, 0, 5, "|cffffcc00您的神秘商店刷新次数还有|r"..(FrequencyMax[PlayerID + 1] - FrequencyT[PlayerID + 1]).."|cffffcc00次|r" )
        elseif 0 < ItemFrequencyNum[PlayerID + 1] then
            local key = "NUMITEM05"
            if PlayerUseShopNumItem(PlayerID, key, 1) then
                local num = CheckPlayerHasShopNumItem(PlayerID, key)
                local text = "|cff66CD00可在“神秘商店”使用立即刷新神秘商店，每使用一次消耗一次刷新令牌。|r|n" .. SetTextColor("当前拥有：" .. num, 0)
                japi.EXSetAbilityDataString(japi.EXGetUnitAbility(Player_Build_Unit[PlayerID + 1], GetId("Q033")), PlayerID + 1, 218, text)
                DisplayTimedTextToPlayer(player, 0, 0, 5, "|cffffcc00已消耗刷新令牌进行刷新。您的刷新令牌还有|r" .. num .. "|cffffcc00个|r" )
                ItemFrequencyNum[PlayerID + 1] = num
                Item_Reset_Fshop(PlayerID, 2)
            else
                DisplayTimedTextToPlayer(player, 0, 0, 5, "|cffffcc00刷新令牌数量不足|r" )
            end
        else
            DisplayTimedTextToPlayer(player, 0, 0, 5, "|cffffcc00您的神秘商店刷新次数已经用完了|r" )
        end
    end   
    --刀圈秋季本 阿哈利姆
    if(itemID == GetId('i311')) then
        Mall_ActivityTask_Update_Autumn(Player(PlayerID),3,1)
    end       
    --刀圈冬季本 驱散寒冬
    if(itemID == GetId('i331')) then
        Mall_ActivityTask_Update_Winter(Player(PlayerID),4,1)
    end
    --刀圈春季战令 抵达永恒
    if(itemID == GetId('i333')) then 
        Mall_ActivityTask_Update_Spring(Player(PlayerID),1,1)
    end
    --刀圈夏季战令 夏日炎炎
    if(itemID == GetId('i331')) then 
        Mall_ActivityTask_Update_Sum(Player(PlayerID),4,1)
    end
    --刀圈夏季战令 冰爽一刻
    if(itemID == GetId('i324')) then 
        Mall_ActivityTask_Update_Sum(Player(PlayerID),5,1)
    end
end

function Item_Fshop_Choose(shop, player)
   --[[  if(2 == GAME_ENDLESS_TYPE or shop ~= Fshop) then
        return
    end
 ]]
    if(shop ~= Fshop) then
        return
    end

    if(GetLocalPlayer() == player) then
        ClearSelection()
        SelectUnit(Player_FShop[GetPlayerId(player) + 1], true)
    end
end

function Season_Awards_ATK_action(unit,player)
    if(GetLocalPlayer() == player) then
        for i, v in ipairs(Season_Awards_ShowARR) do
            if(unit == v[1]) then
                SetUnitAnimationByIndex(v[1],v[2])
                --PlaySound("MetalHeavySlice")
                    if(i == 4)then
                        Play_Sound("BIZMmixdowns.wav", 2)
                    else
                        Play_Sound("111.wav", 2)
                    end
                break
            end
        end
    end
end

--用刷新球碎片重置商店
function Item_Reset_Fshop(PlayerID, type)
    Reset_Fshop_Handler(Player_FShop[PlayerID + 1], 1, Now_Item_List[PlayerID + 1],PlayerID)
    local text = "|cffffcc00您使用了刷新球碎片，神秘商店已经上架了新货物（地图最上方）！|r"
    if 2 == type then
        text = "|cffffcc00您使用了刷新令牌，神秘商店已经上架了新货物（地图最上方）！|r"
    end
    DisplayTimedTextToPlayer( Player(PlayerID), 0, 0, 5, text)
    --刀圈秋季本 百折不回
    Mall_ActivityTask_Update_Autumn(Player(PlayerID),4,1)
--[[     if 1 == GAME_ENDLESS_TYPE or 3 == GAME_ENDLESS_TYPE or 4 == GAME_ENDLESS_TYPE or 5 == GAME_ENDLESS_TYPE then
        Reset_Fshop_Handler(Player_FShop[PlayerID + 1], 1, Now_Item_List[PlayerID + 1],PlayerID)
        DisplayTimedTextToPlayer( Player(PlayerID), 0, 0, 5, "|cffffcc00您使用了刷新球碎片，神秘商店已经上架了新货物（地图最上方）！|r" )
        --刀圈秋季本 百折不回
        Mall_ActivityTask_Update_Autumn(Player(PlayerID),4,1)
    elseif 2 == GAME_ENDLESS_TYPE then
        Reset_Fshop_Handler(Fshop, 2, Now_Item,PlayerID)
        DisplayTextToAll("|cffffcc00玩家|r" .. GetPlayerNameStr(Player(PlayerID)) .. "|cffffcc00使用了刷新球碎片，神秘商店已经上架了新货物（地图最上方）！|r", 5)
        --刀圈秋季本 百折不回       
        Mall_ActivityTask_Update_Autumn(Player(PlayerID),4,1)
    end ]]
end 


