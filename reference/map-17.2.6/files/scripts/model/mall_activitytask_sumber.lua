--成就点数存档
local Players_MallTask_PointList = {}
All_Mall_Task_List_Summer = {}
--2特殊奖励 1积分奖励 0无奖励
local Mall_Reward_List = {
    {1,"<积分10>",10},
    {0,"20",""},
    {0,"30",""},
    {1,"<积分40>",40},
    {0,"50",""},
    {0,"60",""},
    {1,"<积分70>",70},
    {0,"80",""},
    {0,"90"},
    {2,"<光环-夏日冰晶>","k549"},
    {0,"110",""},
    {0,"120",""},
    {0,"130",""},
    {0,"140",""},
    {2,"<翅膀-冰魂素魄>","k550"},
    {0,"160",""},
    {0,"170",""},
    {0,"180",""},
    {0,"190",""},
    {1,"<积分200>",200},
    {0,"210",""},
    {0,"220",""},
    {0,"230",""},
    {0,"240",""},
    {2,"<风行者-猫耳奥蕾莉亚>","k203"},
    {0,"260",""},
    {1,"<积分270>",270},
    {1,"<积分280>",280},
    {2,"<能量圈-冰之女神>","k199"},
    {1,"<积分300>",300}
}

local function AddPlayer_BZ_Tech_Summer(playerID)
    local player_Task_Point = Players_MallTask_PointList[playerID + 1]
    local hasQJBZ = false
    if(CheckPlayerHasShopItem(playerID, "SHOPITEM39"))then
        hasQJBZ = true
    end
    for x,y in pairs(Mall_Reward_List) do
        if (x * 10 > player_Task_Point) then
            return
        else
            --特殊奖励解锁科技
            if(2 == Mall_Reward_List[x][1] and "" ~= Mall_Reward_List[x][3] and true == hasQJBZ ) then
                AddPlayerTechResearched( Player(playerID), GetId(Mall_Reward_List[x][3]), 1 )
            end
        end
    end 
end

--初始化
local function GetPlayer_Mall_Task_List_Summer()
    local task_Arr
    local str 
    local index
    for i, v in pairs(Player_Index_Arr) do
        task_Arr = {
            {"<清凉一夏>","累计使用13次黑暗游侠", 0, 13, 30 ,0},
            {"<守线王者>","累计20局游戏使用透支功能并成功守住刀圈", 0, 20, 20 ,0},
            {"<开箱专家>","累计开启66次箱子", 0, 66, 40 ,0},
            {"<抽卡狂魔>","累计抽黑卡达到66次", 0, 66, 20 ,0},
            {"<完美主义>","累计13局游戏建造4个英雄单位", 0, 13, 40 ,0},
            {"<点兵成金>","累计使用99次点金手", 0, 99, 30 ,0},
            {"<八方支援>","累计得到队友支援的666万金币", 0, 666, 30 ,0},
            {"<神器收藏>","在1局游戏中解锁2个BOSS装备", 0, 1, 50 ,0},
            {"<欧皇肝帝>","累计抽卡得到13次SSR", 0, 13, 40 ,0}
        }
        Players_MallTask_PointList[v + 1] = 0
        index = 1
        --拿到数据并且逆转得到值
        str = DZAPI_GetPlayerDotaTDSumStr(v)
        if(nil == str or "0" == str) then
            str = ""
        -- elseif(-1 ~= IsInTable(GetPlayerName(Player(v)), BC_BZ_PLAYER)) then
        --     str = "13&1680&255&33&20&888&666&66&23"
        else
            str = string.reverse(DZAPI_GetPlayerDotaTDSumStr(v))
        end

        for w in string.gmatch(str, "%d+") do
            task_Arr[index][3] = S2I(w)
            if(task_Arr[index][3] >= task_Arr[index][4]) then
                task_Arr[index][3] = task_Arr[index][4]
                Players_MallTask_PointList[v + 1] = Players_MallTask_PointList[v + 1] + task_Arr[index][5]
            end
            index = index + 1
        end
        All_Mall_Task_List_Summer[v + 1] = task_Arr
        AddPlayer_BZ_Tech_Summer(v)
    end
end
--任务进度详情
local function Mall_ActivityTask_TxtShow_Summer()
    local player = GetTriggerPlayer()
    local playerIndex = GetPlayerId(player) + 1
    local Task_List = All_Mall_Task_List_Summer[playerIndex]
    DisplayTimedTextToPlayer(player, 0, 0, 10, "|cffffcc00您当前的<刀圈夏季本>成就详情：（如果秒退本局获取的进度不保存）|r")
    local content = ""
    local colorN = ""
    local colorS = ""
    local colorJ = ""
    local colorLocal = ""
    local player_Task_Point = Players_MallTask_PointList[playerIndex]
    for i,v in pairs(Task_List) do
        if(v[3] < v[4]) then
            colorN = "cffffcc00"
            colorS = "cffffffff"
            colorLocal = "cffffcc00"
            colorJ = "cffffcc00"
            content = ""
        else
            colorN = "cffffcc00"
            colorS = "c000EEE00"
            colorLocal = "c000EEE00"
            colorJ = "c000EEE00"
            content = "（已达成）"
            --player_Task_Point = player_Task_Point + v[5]
        end
        DisplayTimedTextToPlayer(player, 0, 0, 10, "|" .. colorN .. v[1] .."： |r|" .. colorS ..v[2].."|r|" .. colorLocal .. "（" .. v[3] .. "/" .. v[4] .. "）|r|" .. colorS .. "。成就点：|r|" .. colorJ..v[5] .. content .. "|r。")
    end
    DisplayTimedTextToPlayer(player, 0, 0, 10, " ")
    --如果成就点满了就没有下个奖励了
    local flag = math.floor(player_Task_Point/10)
    if(flag < #Mall_Reward_List) then
        local nextRewardPoint = 0
        repeat
            flag = flag + 1
            nextRewardPoint = nextRewardPoint + 10
        until(0 < Mall_Reward_List[flag][1])

        if(CheckPlayerHasShopItem(playerIndex - 1, "SHOPITEM39")) then
            DisplayTimedTextToPlayer(player, 0, 0, 10, "|cffffcc00<刀圈夏季本>奖励进度为：   |r|cffffffff再获得|cffffcc00"..nextRewardPoint.."成就点|cffffffff即可解锁奖励|cffffcc00"..Mall_Reward_List[flag][2].."|r。")
        else
            DisplayTimedTextToPlayer(player, 0, 0, 10, "|c000EEE00购买<刀圈夏季本>即可获得<黑暗游侠-夜影游侠>，并且达成成就获得成就点可用于解锁下方奖励哦!|r")
        end
    else
        DisplayTimedTextToPlayer(player, 0, 0, 10, "|cffffcc00<刀圈夏季本>奖励进度为：   |r|c000EEE00恭喜您达成完美成就!|r")
    end
    --进度表逻辑
    local finishConten = "<黑暗游侠-夜影游侠>"
    local finishColor = "cff838B8B"
    if(CheckPlayerHasShopItem(playerIndex - 1, "SHOPITEM39"))then
        finishColor = "c000EEE00"
    end
    local NotfinishConten = ""
    local NotfinishColor = "cff838B8B"
    for x,y in pairs(Mall_Reward_List) do
        if (x * 10 > player_Task_Point) then
            NotfinishConten = NotfinishConten .."→→".. y[2]
        else
            finishConten = finishConten .."→→".. y[2]
        end
    end 
    DisplayTimedTextToPlayer(player, 0, 0, 10, "|" ..finishColor..finishConten.."|r|" ..NotfinishColor..NotfinishConten.."|r")
end
--更新逻辑
function Mall_ActivityTask_Update_Summer(player,index, addNum)
   -- DisplayTextToAll("加"..addNum, 8)
    local playerIndex = GetPlayerId(player) + 1
    local Task_List = All_Mall_Task_List_Summer[playerIndex]
    if(nil == Task_List or nil == Task_List[index] or false == CheckPlayerHasShopItem(playerIndex - 1, "SHOPITEM39")) then
        --DisplayTextToAll("没有本子return了", 8)
        return
    end
    local task = Task_List[index] 
    --已完成
    if(task[4] <= task[3]) then
        return
    end

    task[3] = task[3] + addNum

    --完成
    if(task[3] < task[4]) then
        return
    end
    --暂时注掉等于的逻辑，感觉没必要有时候超过也行
    --task[3] = task[4]

    local player_Task_Point = Players_MallTask_PointList[playerIndex]
    local flag = math.floor(player_Task_Point/10)
    --如果有加积分奖励，则立即加积分且存档；如果有解锁奖励，则解锁。
    local addPoint = 0
    while(addPoint < task[5])
    do
        addPoint = addPoint + 10
        flag = flag + 1
        --1.积分奖励 2.解锁道具
        if(1 == Mall_Reward_List[flag][1]) then
            --给积分
            DZAPI_SCROE_UPDATE(player, Mall_Reward_List[flag][3])
        elseif(2 == Mall_Reward_List[flag][1]) then
            AddPlayerTechResearched( player, GetId(Mall_Reward_List[flag][3]), 1 )
        end
    end
    --完成任务存一下
    DZAPI_Update_DotaTDSumStr(playerIndex - 1)

    --完成任务的适合给他更新一下成就点，然后发个公告装个B
    Players_MallTask_PointList[playerIndex] = Players_MallTask_PointList[playerIndex] + task[5]
    player_Task_Point = Players_MallTask_PointList[playerIndex]

    local content = ""
    local nextContent = ""
    --flag = math.floor(player_Task_Point/10)
    --DisplayTextToAll(flag, 8)
    if(flag <= 0 ) then
        return
    end

    if(flag < #Mall_Reward_List) then
        local nextRewardPoint = 0
        while(0 == Mall_Reward_List[flag][1])
        do
            flag = flag + 1
            nextRewardPoint = nextRewardPoint + 10
        end
        if(nextRewardPoint == 0) then
            nextContent = "|cffffffff成功解锁奖励|cffffcc00"..Mall_Reward_List[flag][2].."|r。"
        else
            nextContent = "|cffffffff再获得|cffffcc00"..nextRewardPoint.."成就点|cffffffff即可解锁奖励|cffffcc00"..Mall_Reward_List[flag][2].."|r。"
        end
    else
        nextContent = "|cffffffff成功解锁奖励|cffffcc00"..Mall_Reward_List[#Mall_Reward_List][2].."，|r|c000EEE00达成刀圈夏季本完美成就!|r" 
    end
    content = "|cffffffff恭喜玩家|r" .. GetPlayerNameStr(player) .. "达成<刀圈夏季本>成就|c000EEE00"..task[1].."|r，|cffffffff获得|r|cffffcc00成就点"..task[5].."|r，"..nextContent
    DisplayTextToAll(content, 8)
end

function Mall_ActivityTask_Init_summer()
    local trig = CreateTrigger()
	TriggerRegisterPlayerChatEvent(trig, Player(0), "-XJ", true)
	TriggerRegisterPlayerChatEvent(trig, Player(1), "-XJ", true)
	TriggerRegisterPlayerChatEvent(trig, Player(2), "-XJ", true)
	TriggerRegisterPlayerChatEvent(trig, Player(3), "-XJ", true)
    TriggerAddCondition(trig, Condition(Mall_ActivityTask_TxtShow_Summer))
    GetPlayer_Mall_Task_List_Summer()
end