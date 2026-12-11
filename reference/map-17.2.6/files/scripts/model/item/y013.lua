
local All_Skin_Y013 = {
    ["斯温1"]       = {"蚩尤", "流浪剑客"},
    ["斧王1"]       = {"赤色大将", "斧王"},
    ["利爪熊将"]    =  {"利爪熊将", "熊战士"},
    ["幻灵亡师"]    = {"幻灵亡师", "死灵法师"},
    ["克劳德"]      = {"克劳德", "剑圣"},
    ["桔梗"]        = {"桔梗", "美杜莎"},
    ["深海暴徒"]    = {"深海暴徒", "鱼人守卫"},
    ["恶灵骑士"]    = {"恶灵骑士", "半人马酋长"},
    ["丛林之半神"]  = {"丛林之半神", "受折磨的灵魂"},
    ["百鬼夜行"]    = {"百鬼夜行", "流浪剑客"},
    ["哥布林杀手"]  = {"哥布林杀手", "鱼人夜行者"},
    ["无双魅影"]    = {"无双魅影", "幻影刺客"},
    ["犬夜叉"]      = {"犬夜叉", "流浪剑客"},
    ["玛法里奥"]    = {"玛法里奥", "先知"},
    ["情报窃取者"]  = {"情报窃取者", "赏金猎人"},
    ["火焰领主"]    = {"火焰领主", "小小"},
    ["铁血将军"]    = {"铁血将军", "军团指挥官"},
    ["暗礁守卫"]    = {"暗礁守卫", "鱼人夜行者"},
    ["希尔瓦娜斯"]  = {"希尔瓦娜斯", "黑暗游侠"},
    ["武圣"]        = {"武圣", "斧王"},
    ["黑曜御灵者"]  = {"黑曜御灵者", "殁境神蚀者"},
    ["红袍贤者"]    = {"红袍贤者", "术士"},
    ["恐惧之主"]    = {"恐惧之主", "夜魔"},
    ["新月骑士"]    = {"新月骑士", "月之骑士"},
    ["变体漩涡"]    = {"变体漩涡", "变体精灵"},
    ["寒霜领主"]    = {"寒霜领主", "巫妖"},
    ["烈焰之鳞"]    = {"烈焰之鳞", "龙骑士"},
    ["炼狱魔王"]    = {"炼狱魔王", "深渊领主"},
    ["矮人轰炸机"]  = {"矮人轰炸机", "矮人直升机"},
    ["勇士雷克萨"]  = {"勇士雷克萨", "兽王"},
    ["哪吒三太子"]  = {"哪吒三太子", "幻影长矛手"},
    ["冰晶凤凰"]    = {"冰晶凤凰", "凤凰"},
    ["霜炎之魄"]    = {"霜炎之魄", "双头龙"},

    --接着是非英雄皮肤
    ["工人1"]       = {"霜之公爵", "工人皮肤"},
    ["工人2"]       = {"魂之猎手", "工人皮肤"},
    ["工人3"]       = {"虚空观察者", "工人皮肤"},
    ["工人4"]       = {"萌萌玉兔", "工人皮肤"},
    ["中秋光环"]    = {"中秋光环", "工人光环"},
    ["工人5"]       = {"熊猫斑竹", "工人皮肤"},
    ["十一光环"]    = {"十一光环", "工人光环"},
    ["赛季光环1"]   = {"赛季光环1", "工人光环"},
    ["六芒星"]      = {"六芒星", "工人光环"},
    ["伊利丹"]      = {"伊利丹", "工人皮肤"},
    ["赛季光环2"]   = {"赛季光环2", "工人光环"},
    ["赛季光环3"]   = {"赛季光环3", "工人光环"},
    ["赛季光环4"]   =  {"赛季光环4", "工人光环"},
    ["赛季光环5"]   =  {"赛季光环5", "工人光环"},
    ["赛季光环6"]   = {"赛季光环6", "工人光环"},
    ["星光点点"]    = {"星光点点", "工人装饰"},
    ["刀圈一周年"]  = {"刀圈一周年", "工人称号"},
    ["赛季光环7"]   = {"赛季光环7", "工人光环"},
    ["圣诞老人"]    = {"圣诞老人", "工人皮肤"},
}
local Y013_Skin_Arr = {
    "斯温1",
    "斧王1",
    "利爪熊将",
    "幻灵亡师",
    "克劳德",
    "桔梗",
    "深海暴徒",
    "恶灵骑士",
    "丛林之半神",
    "百鬼夜行",
    "哥布林杀手",
    "无双魅影",
    "犬夜叉",
    "玛法里奥",
    "情报窃取者",
    "火焰领主",
    "铁血将军",
    "暗礁守卫",
    "希尔瓦娜斯",
    "武圣",
    "黑曜御灵者",
    "红袍贤者",
    "恐惧之主",
    "新月骑士",
    "变体漩涡",
    "寒霜领主",
    "烈焰之鳞",
    "炼狱魔王",
    "矮人轰炸机",
    "勇士雷克萨",
    "哪吒三太子",
    "冰晶凤凰",
    "霜炎之魄",
    "工人1",
    "工人2",
    "工人3",
    "工人4",
    "中秋光环",
    "工人5",
    "十一光环",
    "赛季光环1",
    "六芒星",
    "伊利丹",
    "赛季光环2",
    "赛季光环3",
    "赛季光环4",
    "赛季光环5",
    "赛季光环6",
    "星光点点",
    "刀圈一周年",
    "赛季光环7",
    "圣诞老人",
}

local GetSkinNum = 3
local Y013_Open_Arr = {0,0,0,0}
Y013_Item_Arr = {}

local function player_TempListCreate(player,arr)
    local tempList = {}
    for i,v in pairs(arr) do
        if (false == DZAPI_Has_Model(player, GetId(Get_Model_Upgrade(v)))) then
            tempList[#tempList + 1] = v
        end
    end
    return tempList
end

local function tempListCreate(arr)
    local tempList = {}
    for i,v in pairs(arr) do
        tempList[#tempList + 1] = v
    end
    return tempList
end

local function y013_Show(player,getSkinArr)
    if #getSkinArr > 0 then
        local count = SetTextColor("您打开了老玩家回归福袋，获得了稀有道具:")
        DisplayTimedTextToPlayer(player, 0, 0, 13,count)
        local skinData 
        for i, skinKey in pairs(getSkinArr) do
            DZAPI_Score_Buy_Forever_item(player, 0, Get_Model_Upgrade(skinKey))
            skinData = All_Skin_Y013[skinKey]
            if nil ~= skinData then
                count = SetTextColor(skinData[1],4)..SetTextColor("("..skinData[2]..")",2)
                DisplayTimedTextToPlayer(player, 0, 0, 13,count)
            end
        end
        count = SetTextColor("恭喜！！！")
        DisplayTimedTextToPlayer(player, 0, 0, 13,count)
    end
    --DZAPI_Score_Buy_Forever_item(player, 0, Get_Model_Upgrade(skinKey))
end

function y013_Action(unit,useItem)
    --DisplayTextToAll("打开了皮肤礼包",11)
    local player = GetOwningPlayer(unit)
    local PlayerID = GetPlayerId(player) + 1
    if Y013_Open_Arr[PlayerID] > 0 then
        return
    end
    local UsePlayID = IsInTable(useItem, Y013_Item_Arr)
    if -1 == UsePlayID then
        return
    end
    local IsPlayer = IsInTable(UsePlayID, Player_Index_Arr)   
    if -1 == IsPlayer then
        DisplayTimedTextToPlayer(player, 0, 0, 8,"该玩家已经不在游戏中")
        return
    end
    Y013_Open_Arr[PlayerID] = Y013_Open_Arr[PlayerID] + 1
    local playerGetSkinArr = {}
    local tempList = player_TempListCreate(player,Y013_Skin_Arr)
    local listNum = #tempList

    if 0 == listNum then
        DisplayTimedTextToPlayer(player, 0, 0, 5,SetTextColor("福袋里的皮肤您已经全部拥有了！"))
        return
    end
    DZAPI_OpenFuDaiNum_Update(Player(UsePlayID))
    --你没有的最大数量比可以获得的大，那么要随机
    if listNum > GetSkinNum then
        for i = 1, GetSkinNum, 1 do
            randomIndex = GetRandomInt(1, #tempList)
            playerGetSkinArr[i] = tempList[randomIndex]
            tempList[randomIndex] = nil
            tempList = tempListCreate(tempList)
        end

        y013_Show(player,playerGetSkinArr)
        return
    else
        playerGetSkinArr = tempList
        y013_Show(player,playerGetSkinArr)
        return
    end
end

function ShowSkinData()
    local player = GetTriggerPlayer()
    local count = SetTextColor("您还可以从回归福袋里得到的皮肤有：")
    local skinData
    for i,skinKey in pairs(Y013_Skin_Arr) do
        if (false == DZAPI_Has_Model(player, GetId(Get_Model_Upgrade(skinKey)))) then
            skinData = All_Skin_Y013[skinKey]
            if nil ~= skinData then
                count = count..SetTextColor(skinData[1],4)..SetTextColor("("..skinData[2]..")",2).."、"
            end
        end
    end
    DisplayTimedTextToPlayer(player, 0, 0, 13,count)
end
