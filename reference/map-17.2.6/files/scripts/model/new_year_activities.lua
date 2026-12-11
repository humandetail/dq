local japi = require "jass.japi"
--新年活动烟花物品创建
function New_Year_Fireworks()
    local randomNum = GetRandomInt(1, 100)
    local flag = 14
    if cur_monLv < 15 then
        flag = 8
    end
    if (flag > randomNum and 0 == Game_Mode) then
        --创建烟花
        local loc_x
        local loc_y
        local point
        for i, v in pairs(Player_Index_Arr) do
            loc_x = GetLocationX(point_runes[v]) + 10
            loc_y = GetLocationY(point_runes[v]) - 220
            point = Location(loc_x,loc_y)
            CreateItemLoc(GetId("y011"), point)
        end
    end
end

local Gongs_drums_order = {9,9,1}

local function m581_Monster_Death(realAtker,deathUnit)
    local player = GetOwningPlayer(realAtker)

--[[     local randomNum = GetRandomInt(1, 100)
    if 4 > randomNum and 5 <= ActOpenActivity then
        i292_Equipment_drop(realAtker)
    end ]]
    local content
    if(GetUnitTypeId(deathUnit) == GetId('m581'))then
        Gongs_drums_order[1] = Gongs_drums_order[1] - 1
        SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + Gongs_drums_order[1] * 800)
        if(8 == Gongs_drums_order[1])then
           content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00首杀锣鼓lv1！恭喜！！！|r"
            --  content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00第一个切开小南瓜！恭喜！！！|r"
            --  content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00第一个打开圣诞小份礼物！恭喜！！！|r"
            DisplayTextToAll(content, 5)
        end
        return
    end

    if(GetUnitTypeId(deathUnit) == GetId('m582'))then
        Gongs_drums_order[2] = Gongs_drums_order[2] - 1
        SetPlayerState( player, PLAYER_STATE_RESOURCE_LUMBER, GetPlayerState(player, PLAYER_STATE_RESOURCE_LUMBER) + Gongs_drums_order[2] * 100)
        if(8 == Gongs_drums_order[1])then
            content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00首杀锣鼓lv2！恭喜！！！|r"
            -- content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00第一个切开大南瓜！恭喜！！！|r"
            --  content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00第一个打开圣诞中份礼物！恭喜！！！|r"
            DisplayTextToAll(content, 5)
        end
        return
    end
    if GetUnitTypeId(deathUnit) == GetId('m583') then
        if 1 == Gongs_drums_order[3] then
            CreateItemLoc(GetId("i414"), GetUnitLoc(deathUnit))
            CreateItemLoc(GetId("i404"), GetUnitLoc(deathUnit))
           content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00首杀锣鼓lv3！恭喜！！！|r"
            -- content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00第一个切开大大南瓜！恭喜！！！|r"
            -- content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00第一个打开圣诞大份礼物！恭喜！！！|r"
            DisplayTextToAll(content, 5)
        elseif 2 == Gongs_drums_order[3] then
            CreateItemLoc(GetId("i414"), GetUnitLoc(deathUnit))
        elseif 3 == Gongs_drums_order[3] then
            CreateItemLoc(GetId("i404"), GetUnitLoc(deathUnit))
        end
        CreateItemLoc(GetId("i404"), GetUnitLoc(deathUnit))
        CreateItemLoc(GetId("i414"), GetUnitLoc(deathUnit))
        Gongs_drums_order[1] = Gongs_drums_order[1] + 1
    end
end

local function Create_Monster_LuoGu(playerID,monsterId)
    local position
    local Face = 0
    if(0 == playerID)then
        position = Location(-1790,2940)
        Face = 90
    elseif(1 == playerID)then
        position = Location(2940,1790)
        Face = 0
    elseif(2 == playerID)then
        position = Location(1790,-2940)
        Face = 270
    elseif(3 == playerID)then
        position = Location(-2940,-1790)
        Face = 180
    end
    local monster = CreateUnitAtLoc(Player(11), GetId(monsterId), position, Face)
    SetUnitUserData(monster, tonumber("10050" .. playerID))
    CreateDamageTrig(monster, playerID)
    UnitSetUsesAltIcon(monster, true)
    monster = nil
end

function New_Year_Moster()
  DisplayTextToForce(GetPlayersAll(), "新年锣鼓出现了，敲锣打鼓庆新年啊！！！")
    -- DisplayTextToForce(GetPlayersAll(), "金秋佳节，大家切个西瓜助助兴吧！！！")
    -- DisplayTextToForce(GetPlayersAll(), "奇异的南瓜灯出现了，打开南瓜灯看看里面有什么吧！！！")
    -- DisplayTextToForce(GetPlayersAll(), "圣诞树出现了，打开看看圣诞树上挂着什么礼物吧！！！")
    for i, v in pairs(Player_Index_Arr) do
        Create_Monster_LuoGu(v,"m581")
    end
end

function m581_Monster(realAtker,deathUnit)
    m581_Monster_Death(realAtker,deathUnit)
    if(GetUnitTypeId(deathUnit) == GetId('m583')) then
        return
    end
    local playerID = GetPlayerId(GetOwningPlayer(realAtker))
    local mostername = "m582"
    if(GetUnitTypeId(deathUnit) == GetId('m582'))then
        mostername = "m583"
    end
    Create_Monster_LuoGu(playerID,mostername)
end

local Fireworks_Goods_Catalog = { 
    {10, 'i501','i502','i503','i504'},
    {30, 'i138','i145','i155','i177','i272','i184','i161','i202','i209','i215','i217','i220','i226','i230'},
    {160, 'i129','i198','i200','i213','i114','i115','i204','i274','i119','i218','i228','i232','i149','i158','i173','i186','i279','i224','i196'}
}

local function Fireworks_Goods()
    local box_num = {}
    local num_sum = 0
    for i, v in pairs(Fireworks_Goods_Catalog) do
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
    local itemIDArr = Fireworks_Goods_Catalog[index]
    local itemID = itemIDArr[GetRandomInt(2, #itemIDArr)]
    return itemID
end

local Fireworks = {"Fireworkspurple.mdx","Fireworksgreen.mdx","Fireworksblue.mdx","Fireworksred.mdx"}

function y011_Action(unit)
    local randomNum = GetRandomInt(1, 100)
    local player = GetOwningPlayer(unit)
    local content
    local eff
    --开局出烟花钱太多，拉低默认高度
    if 0 == Game_Mode then
        if ( 70 > randomNum ) then
            local sellGold = GetRandomInt(300, 1500)
            SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + sellGold)
            eff = CreateEffAtLoc(Fireworks[GetRandomInt(1, #Fireworks)], GetUnitLoc(unit), 1,2)
            japi.EXSetEffectZ(eff,500)
            -- content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00从六一礼盒中得到了|r" .. sellGold .. "|cffffcc00金币！恭喜！！！|r"
            content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00从神秘烟花中得到了|r" .. sellGold .. "|cffffcc00金币！恭喜！！！|r"
            DisplayTextToAll(content, 5)
        else
            local itemID = Fireworks_Goods()
            UnitAddItem( unit, CreateItem(GetId(itemID), GetUnitX(unit), GetUnitY(unit)) )
            eff = CreateEffAtLoc(Fireworks[GetRandomInt(1, #Fireworks)], GetUnitLoc(unit), 1,2)
            japi.EXSetEffectZ(eff,500)
            -- content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00从六一礼盒中得到了|r" .. japi.EXGetItemDataString(GetId(itemID), 4) .. "|cffffcc00！恭喜！！！|r"
            content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00从神秘烟花中得到了|r" .. japi.EXGetItemDataString(GetId(itemID), 4) .. "|cffffcc00！恭喜！！！|r"
            DisplayTextToAll(content, 5)
        end
    end
end

local lantern_number1 = {}
local lantern_number2 = {}

--[[local lantern_Goods_Catalog = {
    {20, 'i132' , 'i134' , 'i163'},
    {40, 'i259'},
    {60, 'i258'},
    {80, 'i260'},
    {100, 'i128'}
}
 ]]
local XueGaoReward = {
    {3, 'i132', 'i134', 'i263'},
    {6, 'i340', 'i341', 'i342', 'i343', 'i344', 'i345'},
    {30, 'i302', 'i316', 'i322', 'i325', 'i330', 'i332', 'i304', 'i310', 'i320'},
    {50, 'i145', 'i217', 'i177', 'i153', 'i123', 'i141', 'i215', 'i188', 'i155', 'i202', 'i161', 'i220', 'i226', 'i184', 'i138', 'i327', 'i230', 'i256', 'i250', 'i252', 'i254', 'i272', 'i282', 'i308', 'i306', 'i209'},
}  

local function lantern_Goods()
    local box_num = {}
    local num_sum = 0
    for i, v in pairs(XueGaoReward) do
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
    local itemIDArr = XueGaoReward[index]
    local itemID = itemIDArr[GetRandomInt(2, #itemIDArr)]
    return itemID
end

-- local function y012_Open(unit) 
--     local randomNum = GetRandomInt(1, 100)
--     local player = GetOwningPlayer(unit)
--     local playerID = GetPlayerId(player)
--     local worker = Player_Build_Unit[playerID + 1]
--     local content
--     if 0 == Game_Mode then
--         if 70 > randomNum then
--             local sellGold = GetRandomInt(300, 900)
--             SetPlayerState( player, PLAYER_STATE_RESOURCE_LUMBER, GetPlayerState(player, PLAYER_STATE_RESOURCE_LUMBER) + sellGold)
--            content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00成功启动了魔法塔，得到了|r" .. sellGold .. "|cffffcc00木材！恭喜！！！|r"
--             -- content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00的圣诞树挂满了袜子获得|r" .. sellGold .. "|cffffcc00木材！恭喜！！！|r"
--             DisplayTextToAll(content, 5)
--         else
--             local itemID = lantern_Goods()
--             UnitAddItem( worker, CreateItem(GetId(itemID), GetUnitX(worker), GetUnitY(worker)) )
--            content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00成功启动了魔法塔，得到了|r" .. japi.EXGetItemDataString(GetId(itemID), 4) .. "|cffffcc00！恭喜！！！|r"
--             -- content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00的圣诞树挂满了袜子获得|r" .. japi.EXGetItemDataString(GetId(itemID), 4) .. "|cffffcc00！恭喜！！！|r"
--             DisplayTextToAll(content, 5)
--         end
--     end
--     lantern_number1[playerID] = 1
--     lantern_number2[playerID] = 1 
-- end

--雪糕
local function y012_Open(unit)
    local randomNum = GetRandomInt(1, 100)
    local player = GetOwningPlayer(unit)
    local playerID = GetPlayerId(player)
    local worker = Player_Build_Unit[playerID + 1]
    local content
    if 0 == Game_Mode then
        if 60 > randomNum then
            local sellGold = GetRandomInt(300, 900)
            SetPlayerState( player, PLAYER_STATE_RESOURCE_LUMBER, GetPlayerState(player, PLAYER_STATE_RESOURCE_LUMBER) + sellGold)
           content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00挂上灯笼得到了|r" .. sellGold .. "|cffffcc00木材！恭喜！！！|r"
            -- content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00用雪糕签子换取了|r" .. sellGold .. "|cffffcc00木材！恭喜！！！|r"
            DisplayTextToAll(content, 5)
        else
            local itemID = lantern_Goods()
            UnitAddItem( worker, CreateItem(GetId(itemID), GetUnitX(worker), GetUnitY(worker)) )
           content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00挂上灯笼得到了|r" .. japi.EXGetItemDataString(GetId(itemID), 4) .. "|cffffcc00！恭喜！！！|r"
            -- content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00用雪糕签子换取了|r" .. japi.EXGetItemDataString(GetId(itemID), 4) .. "|cffffcc00！恭喜！！！|r"
            DisplayTextToAll(content, 5)
        end
    end
    lantern_number1[playerID] = 1
    lantern_number2[playerID] = 1
end

-- local faceArr = {90,270,180,90}
-- local curXueGaoArr = {341,341,341,341}
-- function y012_Action(unit,defunit)
--     if (GetId("b341") ~= GetUnitTypeId(defunit)) and 
--        (GetId("b342") ~= GetUnitTypeId(defunit)) and
--        (GetId("b343") ~= GetUnitTypeId(defunit)) and
--        (GetId("b344") ~= GetUnitTypeId(defunit)) and
--        (GetId("b345") ~= GetUnitTypeId(defunit)) then
--         return
--     end
--     local player = GetOwningPlayer(defunit)
--     local playerID = GetPlayerId(player)
    
--     local position = GetUnitLoc(defunit)
--     local playerIndex = playerID + 1

--     local curXueGao = curXueGaoArr[playerIndex]
--     local addXueGao = GetRandomInt(1, 345 - curXueGao)
--     local nextXueGao = curXueGao + addXueGao
--     curXueGaoArr[playerIndex] = nextXueGao

--     local content
--     if addXueGao == 4 then
--         content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00一口把雪糕吃的还剩下根签子|r"
--     elseif addXueGao == 3 then
--         content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00一口把雪糕吃的还剩下个底|r"
--     elseif addXueGao == 2 then
--         content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00一口吃了半根雪糕|r"
--     else
--         content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00轻轻的舔了一下雪糕|r"
--     end
--     DisplayTextToAll(content, 5)
--     --print_test("b"..nextXueGao)
--     if nextXueGao == 345 then 
--         y012_Open(defunit)
--     else
--         CreateUnit(player, GetId('b'..nextXueGao), GetLocationX(position), GetLocationY(position), faceArr[playerIndex])
--     end
--     RemoveUnit(defunit)
-- end

-- function New_Year_Lantern()
--     for i, v in pairs(Player_Index_Arr) do
--         local position1
--         local position2
--         if(0 == v)then
--             position1 = Location(-1100,2000)
--             position2 = Location(-640,2000)
--         elseif(1 == v)then
--             position1 = Location(2000,1100)
--             position2 = Location(2000,640)
--         elseif(2 == v)then
--             position1 = Location(1100,-2000)
--             position2 = Location(640,-2000)
--         elseif(3 == v)then
--             position1 = Location(-2000,-1100)
--             position2 = Location(-2000,-640)
--         end
--         if(nil == position1 or nil == position2)then
--             return
--         end
--         --发个信号
--         PingMinimap(GetLocationX(position1), GetLocationY(position1),5)
--         PingMinimap(GetLocationX(position2), GetLocationY(position2),5)
--         DisplayTimedTextToPlayer(Player(v), 0, 0, 5, "|cffffcc00夏日炎炎，想不想来一口雪糕清凉一下！|r" )
        
--         local temp1 = CreateUnit( Player(v), GetId('b'..curXueGaoArr[v + 1]), GetLocationX(position1), GetLocationY(position1), faceArr[v + 1])
--     end
-- end

-- local faceArr = {90,270,180,90}
-- local curXueGaoArr = {341,341,341,341}
function y012_Action(unit,defunit)
   --[[ if (GetId("b341") ~= GetUnitTypeId(defunit)) and 
       (GetId("b342") ~= GetUnitTypeId(defunit)) and
       (GetId("b343") ~= GetUnitTypeId(defunit)) and
       (GetId("b344") ~= GetUnitTypeId(defunit)) and
       (GetId("b345") ~= GetUnitTypeId(defunit)) then
        return
     end ]]

    local player = GetOwningPlayer(defunit)
    local playerID = GetPlayerId(player)
    if(GetId("q094") == GetUnitTypeId(defunit))then
        SetUnitAnimationByIndex(defunit, 1)
        if(nil == lantern_number1[playerID])then
            lantern_number1[playerID] = 0
        end
        if(0 == lantern_number1[playerID] and 0 == lantern_number2[playerID])then
            y012_Open(defunit)
        end
    elseif(GetId("q095") == GetUnitTypeId(defunit))then
        local playerID = GetPlayerId(GetOwningPlayer(defunit))
        SetUnitAnimationByIndex(defunit, 1)
        if(nil == lantern_number2[playerID])then
            lantern_number2[playerID] = 0
        end
        if(0 == lantern_number1[playerID] and 0 == lantern_number2[playerID])then
            y012_Open(defunit)
        end
    end
    
    
    -- local position = GetUnitLoc(defunit)
    -- local playerIndex = playerID + 1
   --[[  content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00狼吞虎咽的吃了雪糕，用雪糕签子换取了|r" .. sellGold .. "|cffffcc00木材！恭喜！！！|r"
    DisplayTextToAll(content, 5) ]]

 --[[   local curXueGao = curXueGaoArr[playerIndex]
    local addXueGao = GetRandomInt(1, 345 - curXueGao)
    local nextXueGao = curXueGao + addXueGao
    curXueGaoArr[playerIndex] = nextXueGao

    local content
    if addXueGao == 4 then
        content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00给圣诞树挂满了只袜子|r"
    elseif addXueGao == 3 then
        content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00给圣诞树挂上了三只袜子|r"
    elseif addXueGao == 2 then
        content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00给圣诞树挂上了两只袜子|r"
    else
        content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00给圣诞树挂上了一只袜子|r"
    end
    DisplayTextToAll(content, 5)
    if nextXueGao == 345 then 
        y012_Open(defunit)
    else
        CreateUnit(player, GetId('b'..nextXueGao), GetLocationX(position), GetLocationY(position), faceArr[playerIndex])
    end
    RemoveUnit(defunit) ]]
end

function New_Year_Lantern()
    for i, v in pairs(Player_Index_Arr) do
        local position1
        local position2
        local Face
        if(0 == v)then
            position1 = Location(-1100,2000)
            position2 = Location(-640,2000)
            Face = 90
        elseif(1 == v)then
            position1 = Location(2000,1100)
            position2 = Location(2000,640)
            Face = 0
        elseif(2 == v)then
            position1 = Location(1100,-2000)
            position2 = Location(640,-2000)
            Face = 270
        elseif(3 == v)then
            position1 = Location(-2000,-1100)
            position2 = Location(-2000,-640)
            Face = 180
        end
        if(nil == position1 or nil == position2)then
            return
        end
        --发个信号
        PingMinimap(GetLocationX(position1), GetLocationY(position1),5)
        PingMinimap(GetLocationX(position2), GetLocationY(position2),5)
        DisplayTimedTextToPlayer(Player(v), 0, 0, 5, "|cffffcc00您的旗帜出现了。给他们挂满灯笼会得到神秘奖励！|r" )
    --    DisplayTimedTextToPlayer(Player(v), 0, 0, 5, "|cffffcc00您的魔法塔出现了，给它们补充魔法元素会得到神秘奖励！|r" )
       -- DisplayTimedTextToPlayer(Player(v), 0, 0, 5, "|cffffcc00金秋佳节，想不想来一口月饼！！|r" )
    --[[   DisplayTimedTextToPlayer(Player(v), 0, 0, 5, "|cffffcc00您的圣诞树出现了，挂上圣诞袜会得到神秘奖励！|r" )
        local temp1 = CreateUnit( Player(v), GetId('b'..curXueGaoArr[v + 1]), GetLocationX(position1), GetLocationY(position1), faceArr[v + 1])
       SetUnitAnimationByIndex(temp1, 0) ]]
        local temp1 = CreateUnit( Player(v), GetId('q094'), GetLocationX(position1), GetLocationY(position1), Face)
        SetUnitAnimationByIndex(temp1, 0) 

        local temp2 = CreateUnit( Player(v), GetId('q095'), GetLocationX(position2), GetLocationY(position2), Face)
        SetUnitAnimationByIndex(temp2, 0) 
    end
end

local Timer_Arr = {}
local Data_Arr = {}
local Activity_mon_Path = {4, 6, 23, 21}
Shengdan_mon_Arr = {}

local function Remove_Santa_Claus(monster)
    if nil ~= monster then
        RemoveUnit(monster)
        Shengdan_mon_Arr = {}
    end
end

local function Give_Gift_loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, Timer_Arr)
    if nil ~= Data_Arr[index][2] and 0 < GetUnitState(Data_Arr[index][2], UNIT_STATE_LIFE) then
        Give_Item(Data_Arr[index][1], Data_Arr[index][2], Data_Arr[index][3], Data_Arr[index][4])
    end
    Data_Arr[index][5] =  Data_Arr[index][5] + 1
    if 18 <=  Data_Arr[index][5] then
        DestroyTimer(timer)
        Data_Arr[index] = nil
        Timer_Arr[index] = nil
    end
end



function Create_Santa_Claus()
    local randomIndex = GetRandomInt(1, 4)
    local monName = "m500"
    local GiftNum = 5
    local Gift_MaxNum = 10
    local locA = GetRectCenter(pos_arr_monster_path[Activity_mon_Path[randomIndex]])
    PingMinimap( GetLocationX(locA), GetLocationY(locA), 2 )
    local monster = CreateUnitAtLoc(Player(10), GetId(monName), locA, 0)

    local i = 1
    while(nil ~= Shengdan_mon_Arr[i])
    do
        i = i + 1
    end
    Shengdan_mon_Arr[i] = monster

    RemoveGuardPosition(monster)
    SetUnitUserData(monster, tonumber(Activity_mon_Path[randomIndex] .. "50" .. randomIndex))
    delayTimeRunFunc(Remove_Santa_Claus, 20,{monster})
    randomIndex = randomIndex + 1
    if(4 < randomIndex) then
        randomIndex = randomIndex - 4
    end
    local locB = GetRectCenter(pos_arr_monster_path[Activity_mon_Path[randomIndex]])
    IssuePointOrderLoc(monster, "move", locB)

    local timer = CreateTimer()
    local index = AddArrAny(Timer_Arr, timer)
    Data_Arr[index] = {Player(10), monster, GiftNum, Gift_MaxNum, 0}
    TimerStart(timer, 1, true, Give_Gift_loop)

end
