--成就点数存档
local Players_MallTask_PointList = {}
All_Mall_Task_List = {}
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
    {2,"<光环-春雷阵阵>","k543"},
    {0,"110",""},
    {0,"120",""},
    {0,"130",""},
    {0,"140",""},
    {2,"<翅膀-彩蝶翩迁>","k541"},
    {0,"160",""},
    {0,"170",""},
    {0,"180",""},
    {0,"190",""},
    {1,"<积分200>",200},
    {0,"210",""},
    {0,"220",""},
    {0,"230",""},
    {0,"240",""},
    {2,"<精灵守卫-樱花妖精>","k156"},
    {0,"260",""},
    {1,"<积分270>",270},
    {1,"<积分280>",280},
    {2,"<能量圈-春节彩灯>","k200"},
    {1,"<积分300>",300}
}

local function AddPlayer_BZ_Tech(playerID)
    local player_Task_Point = Players_MallTask_PointList[playerID + 1]
    local hasQJBZ = false
    if(CheckPlayerHasShopItem(playerID, "SHOPITEM24"))then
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
local function GetPlayer_Mall_Task_List()
    local task_Arr
    local str 
    local index
    for i, v in pairs(Player_Index_Arr) do
        task_Arr = {
            {"<精灵之子>","累计使用小精灵次数超过13次", 0, 13, 30 ,0},
            {"<破坏平衡>","小精灵过载传输的属性值单次超过840点", 0, 840, 20 ,1},
            {"<羁绊降临>","小精灵链接着英雄累计成功传送255次", 0, 255, 40 ,0},
            {"<妖刀炼魂>","累计锻造完美的妖刀33把", 0, 33, 20 ,0},
            {"<第一桶金>","累计20次单次打福利怪获得金币超过3万", 0, 20, 40 ,0},
            {"<富甲一方>","累计打福利怪获得金币超过888万", 0, 888, 30 ,0},
            {"<乐善好施>","累计支援队友的金币超过666万", 0, 666, 40 ,0},
            {"<肉山杀手>","全队累计杀死66个肉山", 0, 66, 50 ,0},
            {"<一掷千金>","累计兑换积分商城或游戏商城英雄卡超过23次", 0, 23, 30 ,0}
        }
        
        Players_MallTask_PointList[v + 1] = 0
        index = 1
        --拿到数据并且逆转得到值
        str = DZAPI_GetPlayerDotaTDSprStr(v)
        if(nil == str or "0" == str) then
            str = ""
        elseif(-1 ~= IsInTable(GetPlayerName(Player(v)), BC_BZ_PLAYER)) then
            str = "13&840&255&33&20&888&666&66&23"
        else
            str = string.reverse(DZAPI_GetPlayerDotaTDSprStr(v))
        end

        for w in string.gmatch(str, "%d+") do
            task_Arr[index][3] = S2I(w)
            if(task_Arr[index][3] >= task_Arr[index][4]) then
                task_Arr[index][3] = task_Arr[index][4]
                Players_MallTask_PointList[v + 1] = Players_MallTask_PointList[v + 1] + task_Arr[index][5]
            end
            index = index + 1
        end
        All_Mall_Task_List[v + 1] = task_Arr
        AddPlayer_BZ_Tech(v)
    end
end
--任务进度详情
local function Mall_ActivityTask_TxtShow()
    local player = GetTriggerPlayer()
    local playerIndex = GetPlayerId(player) + 1
    local Task_List = All_Mall_Task_List[playerIndex]
    DisplayTimedTextToPlayer(player, 0, 0, 10, "|cffffcc00您当前的<刀圈春季本>成就详情：（如果秒退本局获取的进度不保存）|r")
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

        if(CheckPlayerHasShopItem(playerIndex - 1, "SHOPITEM24")) then
            DisplayTimedTextToPlayer(player, 0, 0, 10, "|cffffcc00<刀圈春季本>奖励进度为：   |r|cffffffff再获得|cffffcc00"..nextRewardPoint.."成就点|cffffffff即可解锁奖励|cffffcc00"..Mall_Reward_List[flag][2].."|r。")
        else
            DisplayTimedTextToPlayer(player, 0, 0, 10, "|c000EEE00购买<刀圈春季本>即可获得<精灵守卫-森林妖精>，并且达成成就获得成就点可用于解锁下方奖励哦!|r")
        end
    else
        DisplayTimedTextToPlayer(player, 0, 0, 10, "|cffffcc00<刀圈春季本>奖励进度为：   |r|c000EEE00恭喜您达成完美成就!|r")
    end
    --进度表逻辑
    local finishConten = "<精灵守卫-森林妖精>"
    local finishColor = "cff838B8B"
    if(CheckPlayerHasShopItem(playerIndex - 1, "SHOPITEM24"))then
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
function Mall_ActivityTask_Update(player,index, addNum)
   -- DisplayTextToAll("加"..addNum, 8)
    local playerIndex = GetPlayerId(player) + 1
    local Task_List = All_Mall_Task_List[playerIndex]
    if(nil == Task_List or nil == Task_List[index] or false == CheckPlayerHasShopItem(playerIndex - 1, "SHOPITEM24")) then
        --DisplayTextToAll("没有本子return了", 8)
        return
    end
    local task = Task_List[index]
    --已完成
    if(task[4] <= task[3]) then
        return
    end
    --是否是一次性 替代的成就
    if(task[6] == 1) then
        task[3] = addNum
    else
        task[3] = task[3] + addNum
    end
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
    DZAPI_Update_DotaTDSprStr(playerIndex - 1)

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
        nextContent = "|cffffffff成功解锁奖励|cffffcc00"..Mall_Reward_List[#Mall_Reward_List][2].."，|r|c000EEE00达成刀圈春季本完美成就!|r" 
    end
    content = "|cffffffff恭喜玩家|r" .. GetPlayerNameStr(player) .. "达成<刀圈春季本>成就|c000EEE00"..task[1].."|r，|cffffffff获得|r|cffffcc00成就点"..task[5].."|r，"..nextContent
    DisplayTextToAll(content, 8)
end

function Mall_ActivityTask_Init()
    local trig = CreateTrigger()
	TriggerRegisterPlayerChatEvent(trig, Player(0), "-BZ", true)
	TriggerRegisterPlayerChatEvent(trig, Player(1), "-BZ", true)
	TriggerRegisterPlayerChatEvent(trig, Player(2), "-BZ", true)
	TriggerRegisterPlayerChatEvent(trig, Player(3), "-BZ", true)
    TriggerAddCondition(trig, Condition(Mall_ActivityTask_TxtShow))
    GetPlayer_Mall_Task_List()
end