local japi = require "jass.japi"
local Card_Weight_0 = {}
local Card_Weight_1 = {}
local Card_Weight_2 = {}
local Card_Weight_3 = {}
local Card_Weight_Arr = {Card_Weight_0, Card_Weight_1, Card_Weight_2, Card_Weight_3}

local HeroId_List_STR = {
    GetId('i900'),GetId("i505"),GetId('i507'),GetId('i509'),GetId('i901'),
    GetId('i513'),GetId('i514'),GetId('i902'),GetId("i551"),GetId("i556"),
    GetId("i562"),GetId("i564"),GetId("i566"),GetId("i571"),GetId("i572"),
    GetId("i575"),GetId("i580"),GetId("i584"),GetId("i585"),GetId("i587"),
    GetId("i593"),GetId('i594'),GetId('i596'),GetId('i598'),GetId('i600'),
    GetId('i602'),GetId('i606'),GetId('i608'),GetId('i613'),GetId('i617'),
    GetId('i618'),
}
local HeroId_List_AGI = {
    GetId("i501"),GetId("i503"),GetId("i504"),GetId("i506"),GetId("i510"),
    GetId('i515'),GetId('i906'),GetId("i552"),GetId("i554"),GetId("i557"),
    GetId("i558"),GetId("i561"),GetId("i565"),GetId("i574"),GetId("i568"),
    GetId("i573"),GetId("i576"),GetId("i578"),GetId("i583"),GetId("i588"),
    GetId("i591"),GetId('i595'),GetId('i599'),GetId('i603'),GetId('i604'),
    GetId('i605'),GetId('i609'),GetId('i615'),GetId('i619'),
} 
local HeroId_List_INT = {
    GetId("i502"),GetId("i508"),GetId("i904"),GetId("i511"),GetId("i512"),
    GetId('i903'),GetId("i553"),GetId("i555"),GetId("i559"),GetId("i560"),
    GetId("i563"),GetId("i567"),GetId("i569"),GetId("i570"),GetId("i577"),
    GetId("i579"),GetId("i581"),GetId("i582"),GetId("i586"),GetId("i589"),
    GetId("i590"),GetId("i592"),GetId("i597"),GetId('i601'),GetId('i607'),
    GetId('i610'),GetId('i611'),GetId('i612'),GetId('i614'),GetId('i616')
}
local HeroId_Get_Other = {
    GetId('i901'),GetId('i902'),GetId('i903'),GetId('i906')
}

local function CardWeight_Init_Arr(ID)
    AddArrAny(Card_Weight_0, {100, ID})
    AddArrAny(Card_Weight_1, {100, ID})
    AddArrAny(Card_Weight_2, {100, ID})
    AddArrAny(Card_Weight_3, {100, ID})
end

local function CardWeight_SetData(temp, type)
    for i, v in pairs(temp) do
        SaveInteger(Jglobals.HSTB, type, i, v)
    end
end

local function CardWeight_Update()
    local player = Jglobals.Buy_Weight_Player
    local itemID = Jglobals.Buy_Weight_ItemID
    local type = 0
    local Card_Weight
    if(Player(0) == player) then
        type = Jglobals.TB_TYPE_HERO_WEIGHT_0
        Card_Weight = Card_Weight_0
    elseif(Player(1) == player) then
        type = Jglobals.TB_TYPE_HERO_WEIGHT_1
        Card_Weight = Card_Weight_1
    elseif(Player(2) == player) then
        type = Jglobals.TB_TYPE_HERO_WEIGHT_2
        Card_Weight = Card_Weight_2
    elseif(Player(3) == player) then
        type = Jglobals.TB_TYPE_HERO_WEIGHT_3
        Card_Weight = Card_Weight_3
    end
    local weight = LoadInteger(Jglobals.HSTB, type, itemID)
    for i, v in pairs(Card_Weight) do
        if(itemID == v[2]) then
            v[1] = weight
            break
        end
    end
    table.sort( Card_Weight, function(a,b) return a[1] < b[1] end )
    --[[ for i, v in pairs(Card_Weight) do
        DisplayTextToAll("ID:[" .. StringTypeID(v[2]) .. "]  " .. "权重：[" .. v[1] .. "]", 2)
    end ]]

    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 0 )
end

local function InitBanHeroData()
    local itemList
    if nil ~= Jglobals.BAN_Player_Data_0 and "" ~= Jglobals.BAN_Player_Data_0 then
        itemList = Split(Jglobals.BAN_Player_Data_0, ",")
        for i,v in pairs(itemList) do
            SaveStr(Jglobals.HSTB, Jglobals.TB_BAN_HERO_0, i - 1, v)
        end 
    end
    if nil ~= Jglobals.BAN_Player_Data_1 and "" ~= Jglobals.BAN_Player_Data_1 then
        itemList = Split(Jglobals.BAN_Player_Data_1, ",")
        for i,v in pairs(itemList) do
            SaveStr(Jglobals.HSTB, Jglobals.TB_BAN_HERO_1, i - 1, v)
        end
    end
    
    if nil ~= Jglobals.BAN_Player_Data_2 and "" ~= Jglobals.BAN_Player_Data_2 then
        itemList = Split(Jglobals.BAN_Player_Data_2, ",")
        for i,v in pairs(itemList) do
            SaveStr(Jglobals.HSTB, Jglobals.TB_BAN_HERO_2, i - 1, v)
        end
    end
    if nil ~= Jglobals.BAN_Player_Data_3 and "" ~= Jglobals.BAN_Player_Data_3 then
        itemList = Split(Jglobals.BAN_Player_Data_3, ",")
        for i,v in pairs(itemList) do
            SaveStr(Jglobals.HSTB, Jglobals.TB_BAN_HERO_3, i - 1, v)
        end
    end

    if nil ~= Jglobals.BAN_Player_Data_New_0 and "" ~= Jglobals.BAN_Player_Data_New_0 then
        itemList = Split(Jglobals.BAN_Player_Data_New_0, ",")
        for i,v in pairs(itemList) do
            SaveStr(Jglobals.HSTB, Jglobals.TB_BAN_HERO_0, i + 3, v)
        end 
    end
    if nil ~= Jglobals.BAN_Player_Data_New_1 and "" ~= Jglobals.BAN_Player_Data_New_1 then
        itemList = Split(Jglobals.BAN_Player_Data_New_1, ",")
        for i,v in pairs(itemList) do
            SaveStr(Jglobals.HSTB, Jglobals.TB_BAN_HERO_1, i + 3, v)
        end
    end
    
    if nil ~= Jglobals.BAN_Player_Data_New_2 and "" ~= Jglobals.BAN_Player_Data_New_2 then
        itemList = Split(Jglobals.BAN_Player_Data_New_2, ",")
        for i,v in pairs(itemList) do
            SaveStr(Jglobals.HSTB, Jglobals.TB_BAN_HERO_2, i + 3, v)
        end
    end
    if nil ~= Jglobals.BAN_Player_Data_New_3 and "" ~= Jglobals.BAN_Player_Data_New_3 then
        itemList = Split(Jglobals.BAN_Player_Data_New_3, ",")
        for i,v in pairs(itemList) do
            SaveStr(Jglobals.HSTB, Jglobals.TB_BAN_HERO_3, i + 3, v)
        end
    end
    --Two
    if nil ~= Jglobals.BAN_Player_Data_New_Two_0 and "" ~= Jglobals.BAN_Player_Data_New_Two_0 then
        itemList = Split(Jglobals.BAN_Player_Data_New_Two_0, ",")
        for i,v in pairs(itemList) do
            SaveStr(Jglobals.HSTB, Jglobals.TB_BAN_HERO_0, i + 7, v)
        end 
    end
    if nil ~= Jglobals.BAN_Player_Data_New_Two_1 and "" ~= Jglobals.BAN_Player_Data_New_Two_1 then
        itemList = Split(Jglobals.BAN_Player_Data_New_Two_1, ",")
        for i,v in pairs(itemList) do
            SaveStr(Jglobals.HSTB, Jglobals.TB_BAN_HERO_1, i + 7, v)
        end
    end
    
    if nil ~= Jglobals.BAN_Player_Data_New_Two_2 and "" ~= Jglobals.BAN_Player_Data_New_Two_2 then
        itemList = Split(Jglobals.BAN_Player_Data_New_Two_2, ",")
        for i,v in pairs(itemList) do
            SaveStr(Jglobals.HSTB, Jglobals.TB_BAN_HERO_2, i + 7, v)
        end
    end
    if nil ~= Jglobals.BAN_Player_Data_New_Two_3 and "" ~= Jglobals.BAN_Player_Data_New_Two_3 then
        itemList = Split(Jglobals.BAN_Player_Data_New_Two_3, ",")
        for i,v in pairs(itemList) do
            SaveStr(Jglobals.HSTB, Jglobals.TB_BAN_HERO_3, i + 7, v)
        end
    end

end

Player_HeroExp_0 = {}
Player_HeroExp_1 = {}
Player_HeroExp_2 = {}
Player_HeroExp_3 = {}

local function Creat_HeroExpArr(playerID)

    local i = 0     
    local index = 0
    local unitID = 0         
    local id = ""
    local numExp = 0            --熟练度值
    local lvExp = 0             --熟练度等级    
    local nameList = ""
    local arr
    local player = Player(playerID)

    if(GetPlayerController(player) == MAP_CONTROL_USER and GetPlayerSlotState(player) == PLAYER_SLOT_STATE_PLAYING) then
        local JglobalsArr = {}
        local heroExp_Arr = {}
        if(Player(0) == player) then
            JglobalsArr = Jglobals.HeroExp_Player_0
            heroExp_Arr = Player_HeroExp_0
        elseif(Player(1) == player) then
            JglobalsArr = Jglobals.HeroExp_Player_1
            heroExp_Arr = Player_HeroExp_1
        elseif(Player(2) == player) then
            JglobalsArr = Jglobals.HeroExp_Player_2
            heroExp_Arr = Player_HeroExp_2
        elseif(Player(3) == player) then
            JglobalsArr = Jglobals.HeroExp_Player_3
            heroExp_Arr = Player_HeroExp_3
        end
        i = 0
        while(nil ~= JglobalsArr[i] and "" ~= JglobalsArr[i]) do
            nameList = JglobalsArr[i]
            heroExp_Arr[i] = {}
            arr = heroExp_Arr[i]
            index = 0
            for id in string.gmatch(nameList, "%d+") do
                index = index + 1
                if index <= 10 then
                    numExp = S2I(id) 
                    if(nil == numExp or "" == numExp ) then
                        numExp = 0
                    end
                    if numExp > HeroExp_Total then
                        numExp = HeroExp_Total
                    end
                    arr[index] = numExp
                    if numExp >= HeroExp_Total then
                        numExp = 0
                        lvExp = 10
                    elseif numExp >= 4500 then
                        numExp = numExp - 4500
                        lvExp = 9
                    elseif numExp >= 3600 then
                        numExp = numExp - 3600
                        lvExp = 8
                    elseif numExp >= 2800 then
                        numExp = numExp - 2800
                        lvExp = 7
                    elseif numExp >= 2100 then
                        numExp = numExp - 2100
                        lvExp = 6
                    elseif numExp >= 1500 then
                        numExp = numExp - 1500
                        lvExp = 5
                    elseif numExp >= 1000 then
                        numExp = numExp - 1000
                        lvExp = 4
                    elseif numExp >= 600 then
                        numExp = numExp - 600
                        lvExp = 3
                    elseif numExp >= 300 then
                        numExp = numExp - 300
                        lvExp = 2
                    elseif numExp >= 100 then
                        numExp = numExp - 100 
                        lvExp = 1
                    else
                        lvExp = 0
                    end
                    unitID = index + i * 10
                    SaveInteger(Jglobals.Pro_HSTB, playerID, unitID, numExp)
                    SaveInteger(Jglobals.ProLv_HSTB, playerID, unitID, lvExp)
                end
            end
            i = i + 1
        end
    end
end

function Init_HeroExp_Data()
    Creat_HeroExpArr(0)
    Creat_HeroExpArr(1)
    Creat_HeroExpArr(2)
    Creat_HeroExpArr(3)
end

function CardWeight_Init()
    local obj
    local itemID

    --获取抽卡百分比参数
    Jglobals.WeightProPar = (Item_Tower_SR[2] - Item_Tower_SR[1]) * 100

    SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_0, GetId('i900'), 100)
    SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_1, GetId('i900'), 100)
    SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_2, GetId('i900'), 100)
    SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_3, GetId('i900'), 100)
    
    SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_0, GetId('i904'), 100)
    SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_1, GetId('i904'), 100)
    SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_2, GetId('i904'), 100)
    SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_3, GetId('i904'), 100)
    for id = Item_Tower_SR[1], Item_Tower_SR[2], 1 do
        itemID = GetId("i" .. id)
        CardWeight_Init_Arr(itemID)
        SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_0, itemID, 100)
        SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_1, itemID, 100)
        SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_2, itemID, 100)
        SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_3, itemID, 100)
    end
    for id = Item_Tower_SSR[1], Item_Tower_SSR[2], 1 do
        itemID = GetId("i" .. id)
        SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_0, itemID, 100)
        SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_1, itemID, 100)
        SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_2, itemID, 100)
        SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_3, itemID, 100)
    end
    for i, v in pairs(HeroId_Get_Other) do
        SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_0, v, -1)
        SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_1, v, -1)
        SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_2, v, -1)
        SaveInteger(Jglobals.HSTB, Jglobals.TB_TYPE_HERO_WEIGHT_3, v, -1)
    end
    CardWeight_SetData(HeroId_List_STR, Jglobals.TB_TYPE_HERO_STR)
    CardWeight_SetData(HeroId_List_AGI, Jglobals.TB_TYPE_HERO_AGI)
    CardWeight_SetData(HeroId_List_INT, Jglobals.TB_TYPE_HERO_INT)
    InitBanHeroData()

    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 301 )

    local trig = CreateTrigger()
	TriggerRegisterPlayerStateEvent(trig, Player(11), PLAYER_STATE_RESOURCE_GOLD, EQUAL, 302 )
    TriggerAddAction(trig, CardWeight_Update)

    Init_HeroExp_Data()
end

function CardWeight_Get_SR_RandomID(playerID)
    local Card_Weight = Card_Weight_Arr[playerID + 1]
    local num_arr = {}
    local num_sum = 0
    for i, v in pairs(Card_Weight) do
        num_arr[#num_arr + 1] = v[1]
        num_sum = num_sum + v[1]
    end
    local flag_num = GetRandomInt(1, num_sum)
    local index = 0
    for i, v in pairs(num_arr) do
        if(flag_num <= v) then
            index = i
            break
        end
        flag_num = flag_num - v
    end
    local type = 0
    if(0== playerID) then
        type = Jglobals.TB_TYPE_HERO_WEIGHT_0
    elseif(1 == playerID) then
        type = Jglobals.TB_TYPE_HERO_WEIGHT_1
    elseif(2 == playerID) then
        type = Jglobals.TB_TYPE_HERO_WEIGHT_2
    elseif(3 == playerID) then
        type = Jglobals.TB_TYPE_HERO_WEIGHT_3
    end
    local itemIDArr = Card_Weight[index]
    local itemID = itemIDArr[2]
    if(100 < itemIDArr[1]) then
        itemIDArr[1] = 100
        SaveInteger(Jglobals.HSTB, type, itemID, itemIDArr[1])
        Jglobals.Weight_Update_Player = playerID
        Jglobals.Weight_Update_ItemID = itemID
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 303 )
        table.sort( Card_Weight, function(a,b) return a[1] < b[1] end )
        DisplayTimedTextToPlayer(Player(playerID), 0, 0, 5, "|cffffcc00您通过黑卡抽到了|r" .. Get_ItemData_By_ID(itemID, "Name") .. "|cffffcc00,该英雄卡权重被重置。|r")
    end
    return itemID
end