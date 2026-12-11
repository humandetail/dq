--成就点数存档
local Players_MallTask_PointList_Sum = {}
All_Mall_Task_List_Sum = {}
--2特殊奖励 1积分奖励 0无奖励
local Mall_Reward_List_Sum = {
    {1,"<积分10>",10,0},
    {0,"20","",0},
    {0,"30","",0},
    {2,"<狂暴洗劫者-赤色恶灵>","k243",0},
    {0,"50","",0},
    {0,"60","",0},
    {2,"<光环-能量和弦>","k244",0},
    {0,"80","",0},
    {0,"90","",0},
    {2,"<能量圈-鸟居>","k245",1},
    {0,"110","",0},
    {0,"120","",0},
    {2,"<恐怖之狼-银色獠牙>","k246",1},
    {0,"140","",0},
    {0,"150","",0},
    {2,"<冰女-雪域巫女>","k252",1},
    {0,"170","",0},
    {0,"180","",0},
    {2,"<翅膀-朦胧月色>","k247",1},
    {0,"200","",0},
    {0,"210","",0},
    {2,"<谜团-死兆星>","k248",1},
    {0,"230","",0},
    {0,"240","",0},
    {2,"<海龟-玄武>","k249",0},
    {0,"260","",0},
    {0,"270","",0},
    {2,"<龙卵领主-龙魂使者>","k250",1},
    {0,"290","",0},
    {1,"<积分200>",200,0}
}

local function AddPlayer_BZ_Tech_Sum(playerID)
    local player_Task_Point = Players_MallTask_PointList_Sum[playerID + 1]
    local hasDJBZ = false
    if(CheckPlayerHasShopItem(playerID, "SHOPITEM75"))then
        hasDJBZ = true
    end
    for x,y in pairs(Mall_Reward_List_Sum) do
        if (x * 10 > player_Task_Point) then
            return
        else
            --特殊奖励解锁科技
            if(2 == Mall_Reward_List_Sum[x][1] and "" ~= Mall_Reward_List_Sum[x][3]) then
                if 0 == Mall_Reward_List_Sum[x][4] or true == hasDJBZ then
                    AddPlayerTechResearched( Player(playerID), GetId(Mall_Reward_List_Sum[x][3]), 1 )
                end
            end
        end
    end 
end

--初始化
local function GetPlayer_Mall_Task_List_Sum()
    local task_Arr
    local str 
    local index
    for i, v in pairs(Player_Index_Arr) do
                                            --3自己的次数  4 任务需要次数 5加的积分
        task_Arr = {
            {"<沙漠暴君>","累计使用沙王次数超过10次", 0, 10, 30 ,0},
            {"<龙魂使者>","累计使用15次龙卵领主", 0, 15, 50 ,0},
            {"<迷雾弥漫>","累计使用5次谜团", 0, 5, 40 ,0},
            {"<夏日炎炎>","累计购买魔焰之心15次", 0, 15, 20 ,0},
            {"<冰爽一刻>","累计购买雪落法杖10次", 0, 10, 40 ,0},
            {"<燃烧殆尽>","累计触发灰烬兜帽被动100次", 0, 100, 30 ,0},
            {"<幽冥鬼火>","累计使用冥火诅咒30次", 0, 30, 30 ,0},
            {"<天赋异禀>","累计在游戏中达到5次八星以上天赋", 0, 5, 20 ,0},
            {"<宝箱达人>","累计在游戏中开启宝箱50次", 0, 50, 40 ,0}
        }
        Players_MallTask_PointList_Sum[v + 1] = 0
        index = 1
        --拿到数据并且逆转得到值
        str = DZAPI_GetPlayerDotaTDWarStr_Sum(v)
        if(nil == str or "0" == str) then
            str = ""
        else
            str = string.reverse(DZAPI_GetPlayerDotaTDWarStr_Sum(v))
        end

        for w in string.gmatch(str, "%d+") do
            task_Arr[index][3] = S2I(w)
            if(task_Arr[index][3] >= task_Arr[index][4]) then
                task_Arr[index][3] = task_Arr[index][4]
                Players_MallTask_PointList_Sum[v + 1] = Players_MallTask_PointList_Sum[v + 1] + task_Arr[index][5]
            end
            index = index + 1
        end
        All_Mall_Task_List_Sum[v + 1] = task_Arr
        AddPlayer_BZ_Tech_Sum(v)
    end
end
--任务进度详情
local function Mall_ActivityTask_TxtShow_Sum()
    local player = GetTriggerPlayer()
    local playerIndex = GetPlayerId(player) + 1
    local Task_List = All_Mall_Task_List_Sum[playerIndex]
    DisplayTimedTextToPlayer(player, 0, 0, 10, "|cffffcc00您当前的<夏季战令任务>成就详情：（如果秒退本局获取的进度不保存）|r")
    local content = ""
    local colorN = ""
    local colorS = ""
    local colorJ = ""
    local colorLocal = ""
    local player_Task_Point = Players_MallTask_PointList_Sum[playerIndex]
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
        end
        DisplayTimedTextToPlayer(player, 0, 0, 10, "|" .. colorN .. v[1] .."： |r|" .. colorS ..v[2].."|r|" .. colorLocal .. "（" .. v[3] .. "/" .. v[4] .. "）|r|" .. colorS .. "。成就点：|r|" .. colorJ..v[5] .. content .. "|r。")
    end
    DisplayTimedTextToPlayer(player, 0, 0, 10, " ")
    --如果成就点满了就没有下个奖励了
    local flag = math.floor(player_Task_Point/10)
    if(flag < #Mall_Reward_List_Sum) then
        local nextRewardPoint = 0
        repeat
            flag = flag + 1
            nextRewardPoint = nextRewardPoint + 10
        until(0 < Mall_Reward_List_Sum[flag][1])

        DisplayTimedTextToPlayer(player, 0, 0, 10, "|cffffcc00<夏季战令任务>奖励进度为：|r|cffffffff再获得|cffffcc00"..nextRewardPoint.."成就点|cffffffff即可解锁奖励|cffffcc00"..Mall_Reward_List_Sum[flag][2].."|r|cffEE7621(购买夏季战令可解锁战令任务豪华版橙色奖励)|r")
    else
        DisplayTimedTextToPlayer(player, 0, 0, 10, "|c000EEE00恭喜您达成<夏季战令任务>完美成就!|r|cffEE7621(购买夏季战令可解锁豪华版橙色奖励)|r")
    end
    --进度表逻辑
    local haveDJBZ = false
    local DJBZConten = "|cffEE7621<沙王-沙漠皇帝>|r"
    if(CheckPlayerHasShopItem(playerIndex - 1, "SHOPITEM75"))then
        haveDJBZ = true
        DJBZConten = "|c000EEE00<沙王-沙漠皇帝>|r"
    end
    local NotfinishColor = "|cff838B8B"          --灰色
    local finishColor = "|c000EEE00"             --绿色
    local BZGiftColor = "|cffEE7621"             --橙色
    local notBZGiftColor = "|cff5CACEE"          --蓝色
    for x,y in pairs(Mall_Reward_List_Sum) do
        if (x * 10 > player_Task_Point) then
            if 0 ~= y[4] then
                DJBZConten = DJBZConten.."→→".. BZGiftColor..y[2].."|r"
            else
                DJBZConten = DJBZConten.."→→".. NotfinishColor..y[2].."|r"
            end
        else
            if 0 ~= y[4] and false == haveDJBZ then
                DJBZConten = DJBZConten.."→→".. BZGiftColor..y[2].."|r"
            else
                DJBZConten = DJBZConten.."→→".. finishColor..y[2].."|r"
            end
        end
    end 
    DisplayTimedTextToPlayer(player, 0, 0, 10, DJBZConten)
end
--更新逻辑
function Mall_ActivityTask_Update_Sum(player,index, addNum)
   -- DisplayTextToAll("加"..addNum, 8)
    local playerIndex = GetPlayerId(player) + 1
    local Task_List = All_Mall_Task_List_Sum[playerIndex]
    if(nil == Task_List or nil == Task_List[index]) then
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

    local player_Task_Point = Players_MallTask_PointList_Sum[playerIndex]
    local flag = math.floor(player_Task_Point/10)
    --如果有加积分奖励，则立即加积分且存档；如果有解锁奖励，则解锁。
    local addPoint = 0
    local hasDJBZ = false
    if(CheckPlayerHasShopItem(playerIndex - 1, "SHOPITEM75"))then
        hasDJBZ = true
    end
    while(addPoint < task[5])
    do
        addPoint = addPoint + 10
        flag = flag + 1
        --1.积分奖励 2.解锁道具
        if(1 == Mall_Reward_List_Sum[flag][1]) then
            --给积分
            DZAPI_SCROE_UPDATE(player, Mall_Reward_List_Sum[flag][3])
        elseif(2 == Mall_Reward_List_Sum[flag][1]) then
            if hasDJBZ == true or 0 == Mall_Reward_List_Sum[flag][4] then
                AddPlayerTechResearched( player, GetId(Mall_Reward_List_Sum[flag][3]), 1 )
            end
        end
    end
    --完成任务存一下
    DZAPI_Update_DotaTDWarStr_Sum(playerIndex - 1)

    --完成任务的适合给他更新一下成就点，然后发个公告装个B
    Players_MallTask_PointList_Sum[playerIndex] = Players_MallTask_PointList_Sum[playerIndex] + task[5]
    player_Task_Point = Players_MallTask_PointList_Sum[playerIndex]

    local content = ""
    local nextContent = ""
    --flag = math.floor(player_Task_Point/10)
    --DisplayTextToAll(flag, 8)
    if(flag <= 0 ) then
        return
    end

    if(flag < #Mall_Reward_List_Sum) then
        local nextRewardPoint = 0
        while(0 == Mall_Reward_List_Sum[flag][1])
        do
            flag = flag + 1
            nextRewardPoint = nextRewardPoint + 10
        end
        if(nextRewardPoint == 0) then
            nextContent = "|cffffffff成功解锁奖励|cffffcc00"..Mall_Reward_List_Sum[flag][2].."|r。"
        else
            nextContent = "|cffffffff再获得|cffffcc00"..nextRewardPoint.."成就点|cffffffff即可解锁奖励|cffffcc00"..Mall_Reward_List_Sum[flag][2].."|r。"
        end
    else
        nextContent = "|cffffffff成功解锁奖励|cffffcc00"..Mall_Reward_List_Sum[#Mall_Reward_List_Sum][2].."，|r|c000EEE00达成夏季战令任务完美成就!|r" 
    end
    content = "|cffffffff恭喜玩家|r" .. GetPlayerNameStr(player) .. "达成<夏季战令任务>成就|c000EEE00"..task[1].."|r，|cffffffff获得|r|cffffcc00成就点"..task[5].."|r，"..nextContent
    DisplayTextToAll(content, 8)
end

function Mall_ActivityTask_Init_Sum_War()
    local trig = CreateTrigger()
	TriggerRegisterPlayerChatEvent(trig, Player(0), "-xz", true)
	TriggerRegisterPlayerChatEvent(trig, Player(1), "-xz", true)
	TriggerRegisterPlayerChatEvent(trig, Player(2), "-xz", true)
	TriggerRegisterPlayerChatEvent(trig, Player(3), "-xz", true)
    TriggerAddCondition(trig, Condition(Mall_ActivityTask_TxtShow_Sum))
    GetPlayer_Mall_Task_List_Sum()
end