
local ActivityTask_Player_List = {}

local function ActivityTask_Init_Data()
    local task_Arr
    for i, v in pairs(Player_Index_Arr) do
        task_Arr = {
            {"击杀3000个敌人", 0, 3000, 200 },
            {"直接秒杀一只血量在80%以上的年兽", 0, 1, 300},
            {"深渊模式下自己击杀一只15层以上的深渊巨龙", 0, 1, 200},
            {"队伍里有小于5级的新人并且坚持到55波肉山", 0, 1, 200},
            {"击杀一个最终BOSS肉山", 0, 1, 100},
            {"使用黑色卡片超过3次", 0, 3, 100},
            {"使用红色卡片超过5次", 0, 5, 100},
            {"使用橙色卡片超过15次", 0, 15, 100},
            {"使用蓝色卡片超过30次", 0, 30, 100}
        }
        ActivityTask_Player_List[v + 1] = task_Arr
    end
end

local function ActivityTask_TxtShow()
    local player = GetTriggerPlayer()
    local playerID = GetPlayerId(player)
    DisplayTimedTextToPlayer(player, 0, 0, 10, "|cffffcc00您当前新年任务进度（任务进度不记录存档，每局重置）：|r")
    local content = ""
    local colorS = ""
    local colorLocal = ""
    local index = 1
    for i,v in pairs(ActivityTask_Player_List[playerID + 1]) do
        if(v[2] < v[3]) then
            colorS = "cffffffff"
            colorLocal = "cffffcc00"
            content = ""
        else
            colorS = "c000EEE00"
            colorLocal = "c000EEE00"
            content = "（已领）"
        end
        DisplayTimedTextToPlayer(player, 0, 0, 10, "-|" .. colorS .. v[1] .. "|r|" .. colorLocal .. "（" .. v[2] .. "/" .. v[3] .. "）|r|" .. colorS .. "奖励：" .. v[4] .. "点新年积分" .. content .. "|r")
        index = index + 1
    end
end

function ActivityTask_Update(player, index, addNum)
    local playerID = GetPlayerId(player)
    if(nil == ActivityTask_Player_List[playerID + 1] or nil == ActivityTask_Player_List[playerID + 1][index]) then
        return
    end
    local task = ActivityTask_Player_List[playerID + 1][index]
    --已完成
    if(task[3] <= task[2]) then
        return
    end
    task[2] = task[2] + addNum
    --完成
    if(task[2] < task[3]) then
        return
    end
    task[2] = task[3]
    local addScore = task[4]
    DZAPI_ACT_SCORE_SET(player, addScore)
    DisplayTimedTextToPlayer(player, 0, 0, 10, "|c000EEE00恭喜您，完成新年任务：" .. task[1] .. "，奖励" .. addScore .. "点新年积分|r")
end

function ActivityTask_Init()
    local trig = CreateTrigger()
	TriggerRegisterPlayerChatEvent(trig, Player(0), "-rw", true)
	TriggerRegisterPlayerChatEvent(trig, Player(1), "-rw", true)
	TriggerRegisterPlayerChatEvent(trig, Player(2), "-rw", true)
	TriggerRegisterPlayerChatEvent(trig, Player(3), "-rw", true)
    TriggerAddCondition(trig, Condition(ActivityTask_TxtShow))
    ActivityTask_Init_Data()
end