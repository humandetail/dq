--成就点数存档
local Players_MallTask_PointList = {}
All_Mall_Task_List_Winter = {}
--2特殊奖励 1积分奖励 0无奖励
local Mall_Reward_List = {
    {1,"<积分10>",10,0},
    {0,"20","",0},
    {0,"30","",0},
    {2,"<鱼人守卫-怒海狂鲨>","k213",0},
    {0,"50","",0},
    {0,"60","",0},
    {2,"<光环-伊始之时>","k558",1},
    {0,"80","",0},
    {0,"90","",0},
    {2,"<能量圈-爱尔丁-破日者>","k210",1},
    {0,"110","",0},
    {0,"120","",0},
    {2,"<潮汐猎人-多情浪子>","k215",1},
    {0,"140","",0},
    {0,"150","",0},
    {1,"<积分130>",130,0},
    {0,"170","",0},
    {0,"180","",0},
    {2,"<翅膀-朦胧紫翼>","k559",1},
    {0,"200","",0},
    {0,"210","",0},
    {2,"<骷髅王-凛冬君主>","k214",1},
    {0,"230","",0},
    {0,"240","",0},
    {2,"<装饰-灵气环绕>","k211",0},
    {0,"260","",0},
    {0,"270","",0},
    {2,"<食人魔魔法师-冰焰魔躯>","k212",0},
    {0,"290","",0},
    {1,"<积分200>",200,0}
}

local function AddPlayer_BZ_Tech_Winter(playerID)
    local player_Task_Point = Players_MallTask_PointList[playerID + 1]
    local hasDJBZ = false
    if(CheckPlayerHasShopItem(playerID, "SHOPITEM60"))then
        hasDJBZ = true
    end
    for x,y in pairs(Mall_Reward_List) do
        if (x * 10 > player_Task_Point) then
            return
        else
            --特殊奖励解锁科技
            if(2 == Mall_Reward_List[x][1] and "" ~= Mall_Reward_List[x][3]) then
                if 0 == Mall_Reward_List[x][4] or true == hasDJBZ then
                    AddPlayerTechResearched( Player(playerID), GetId(Mall_Reward_List[x][3]), 1 )
                end
            end
        end
    end 
end

--初始化
local function GetPlayer_Mall_Task_List_Winter()
    local task_Arr
    local str 
    local index
    for i, v in pairs(Player_Index_Arr) do
        task_Arr = {
            {"<凛冬已至>","累计5次把骷髅战士升级成为骷髅王", 0, 5, 30 ,0},
            {"<点金圣手>","累计使用点金手获得金币50000", 0, 50000, 30 ,0},
            {"<两个脑袋>","累计5次把食人魔升级成为食人魔魔法师", 0, 5, 30 ,0},
            {"<温暖寒冬>","累计在神秘商店购买魔焰之心15次", 0, 15, 30 ,0},
            {"<战意无限>","累计使用5次刚背兽", 0, 5, 40 ,0},
            {"<萌新强助>","累计10局游戏升级献祭塔max", 0, 10, 30 ,0},
            {"<我爱5换1>","累计在突破卡兑换商店兑换突破卡10次", 0, 10, 30 ,0},
            {"<神能之赐>","累计使用20次神能之书", 0, 20, 40 ,0},
            {"<寒冬雪落>","累计释放雪落法杖技能50次", 0, 50, 40 ,0}
        }
        Players_MallTask_PointList[v + 1] = 0
        index = 1
        --拿到数据并且逆转得到值
        str = DZAPI_GetPlayerDotaTDWinStr(v)
        if(nil == str or "0" == str) then
            str = ""
        else
            str = string.reverse(DZAPI_GetPlayerDotaTDWinStr(v))
        end

        for w in string.gmatch(str, "%d+") do
            task_Arr[index][3] = S2I(w)
            if(task_Arr[index][3] >= task_Arr[index][4]) then
                task_Arr[index][3] = task_Arr[index][4]
                Players_MallTask_PointList[v + 1] = Players_MallTask_PointList[v + 1] + task_Arr[index][5]
            end
            index = index + 1
        end
        All_Mall_Task_List_Winter[v + 1] = task_Arr
        AddPlayer_BZ_Tech_Winter(v)
    end
end
--任务进度详情
local function Mall_ActivityTask_TxtShow_Winter()
    local player = GetTriggerPlayer()
    local playerIndex = GetPlayerId(player) + 1
    local Task_List = All_Mall_Task_List_Winter[playerIndex]
    DisplayTimedTextToPlayer(player, 0, 0, 10, "|cffffcc00您当前的<冬季任务>成就详情：（如果秒退本局获取的进度不保存）|r")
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

        DisplayTimedTextToPlayer(player, 0, 0, 10, "|cffffcc00<冬季任务>奖励进度为：|r|cffffffff再获得|cffffcc00"..nextRewardPoint.."成就点|cffffffff即可解锁奖励|cffffcc00"..Mall_Reward_List[flag][2].."|r|cffEE7621(购买刀圈冬季本可解锁冬季任务豪华版橙色奖励)|r")
    else
        DisplayTimedTextToPlayer(player, 0, 0, 10, "|c000EEE00恭喜您达成<冬季任务>完美成就!|r|cffEE7621(购买刀圈冬季本可解锁豪华版橙色奖励)|r")
    end
    --进度表逻辑
    local haveDJBZ = false
    local DJBZConten = "|cffEE7621<刚背兽-紫金兽王>|r"
    if(CheckPlayerHasShopItem(playerIndex - 1, "SHOPITEM60"))then
        haveDJBZ = true
        DJBZConten = "|c000EEE00<刚背兽-紫金兽王>|r"
    end
    local NotfinishColor = "|cff838B8B"          --灰色
    local finishColor = "|c000EEE00"             --绿色
    local BZGiftColor = "|cffEE7621"             --橙色
    local notBZGiftColor = "|cff5CACEE"          --蓝色
    for x,y in pairs(Mall_Reward_List) do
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
function Mall_ActivityTask_Update_Winter(player,index, addNum)
   -- DisplayTextToAll("加"..addNum, 8)
    local playerIndex = GetPlayerId(player) + 1
    local Task_List = All_Mall_Task_List_Winter[playerIndex]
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

    local player_Task_Point = Players_MallTask_PointList[playerIndex]
    local flag = math.floor(player_Task_Point/10)
    --如果有加积分奖励，则立即加积分且存档；如果有解锁奖励，则解锁。
    local addPoint = 0
    local hasDJBZ = false
    if(CheckPlayerHasShopItem(playerIndex - 1, "SHOPITEM60"))then
        hasDJBZ = true
    end
    while(addPoint < task[5])
    do
        addPoint = addPoint + 10
        flag = flag + 1
        --1.积分奖励 2.解锁道具
        if(1 == Mall_Reward_List[flag][1]) then
            --给积分
            DZAPI_SCROE_UPDATE(player, Mall_Reward_List[flag][3])
        elseif(2 == Mall_Reward_List[flag][1]) then
            if hasDJBZ == true or 0 == Mall_Reward_List[flag][4] then
                AddPlayerTechResearched( player, GetId(Mall_Reward_List[flag][3]), 1 )
            end
        end
    end
    --完成任务存一下
    DZAPI_Update_DotaTDWinStr(playerIndex - 1)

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
        nextContent = "|cffffffff成功解锁奖励|cffffcc00"..Mall_Reward_List[#Mall_Reward_List][2].."，|r|c000EEE00达成刀圈冬季任务完美成就!|r" 
    end
    content = "|cffffffff恭喜玩家|r" .. GetPlayerNameStr(player) .. "达成<刀圈冬季任务>成就|c000EEE00"..task[1].."|r，|cffffffff获得|r|cffffcc00成就点"..task[5].."|r，"..nextContent
    DisplayTextToAll(content, 8)
end

function Mall_ActivityTask_Init_Winter()
    local trig = CreateTrigger()
	TriggerRegisterPlayerChatEvent(trig, Player(0), "-DJ", true)
	TriggerRegisterPlayerChatEvent(trig, Player(1), "-DJ", true)
	TriggerRegisterPlayerChatEvent(trig, Player(2), "-DJ", true)
	TriggerRegisterPlayerChatEvent(trig, Player(3), "-DJ", true)
    TriggerAddCondition(trig, Condition(Mall_ActivityTask_TxtShow_Winter))
    GetPlayer_Mall_Task_List_Winter()
end