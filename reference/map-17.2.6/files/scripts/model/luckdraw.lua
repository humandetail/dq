
LuckDraw = {}
LuckDraw.Shop = nil

local PlayerShop  = {}
local japi = require "jass.japi"
local LuckDrawReward = {}

--抽奖次数
local PlayerLuckDrawNum = {}

local LuckDrawTimer = {}
local LoopNumArr = {}
local NowNumArr = {}
local MaxNumArr = {}

--皮肤
local rewardSkin = {
    -- "工人1",
    -- "工人2",
    -- "工人3", 
    -- "斯温1",
    -- "斧王1", 
    -- "工人4",
    -- "中秋光环",
    -- "工人5",
    -- "十一光环",
    -- "利爪熊将", 
    -- "幻灵亡师",
    -- "克劳德",
    -- "桔梗",
    -- "赛季光环1",
    -- "深海暴徒",
    -- "恶灵骑士",
    -- "丛林之半神",
    -- "百鬼夜行",
    -- "赛季光环2", 
    "哥布林杀手",
    -- "无双魅影",
    -- "犬夜叉",
    -- "玛法里奥",
    -- "情报窃取者",
    -- "火焰领主",
    -- "机械地精",
    -- "赛季光环3",
    -- "铁血将军",
    -- "暗礁守卫",
    -- "伊利丹",
    -- "希尔瓦娜斯", 
    -- "赛季光环4",
    -- "武圣",
    -- "黑曜御灵者",
    -- "红袍贤者",
    -- "赛季光环5",
    -- "恐惧之主",
    "新月骑士",
    -- "变体漩涡",
    -- "圣诞老人",
    -- "寒霜领主",
    -- "烈焰之鳞",
    -- "赛季光环6",
    "炼狱魔王",
    -- "星光点点",
    "矮人轰炸机",
    -- "刀圈一周年",
    "勇士雷克萨",
    "赛季光环7",
    "极寒幽魂",
    "哪吒三太子",
    "冰晶凤凰",
    -- "圣诞称号",
    "霜炎之魄",
    "鬼武烈焰",
    "炎雷闪魄",
    "暗鸦萨满",
    "新春快乐",
    "拍拍拳师", 
    "赛季光环8",
    "冰域狼王",
    "暗夜女神",
    "寒狱刺客",
    "冰骨箭神",
    "三藏法师",
    "暗黑小魔女",
    "赛季光环9",
    "海滩丽影",
    "刀圈三周年",
}
    -- "七夕称号",
    -- "十一称号",



local rewardKey = {
    "i413",
    "i414"
}


local rewardItem_1 = {
    {1, 'i302', 'i316', 'i322', 'i325', 'i330', 'i332', 'i304', 'i310', 'i320'},
    {20, 'i129', 'i198', 'i200', 'i213', 'i114', 'i115', 'i204', 'i274', 'i119', 'i218', 'i196', 'i135', 'i228', 'i232', 'i149', 'i158', 'i173', 'i186', 'i279', 'i224', 'i179'},
    {30, 'i145', 'i217', 'i177', 'i153', 'i123', 'i141', 'i215', 'i188', 'i155', 'i202', 'i161', 'i220', 'i226', 'i184', 'i138', 'i327', 'i230', 'i256', 'i250', 'i252', 'i254', 'i272', 'i282', 'i308', 'i306', 'i209'},
}

local rewardItem_2 = {
    {3, 'i340', 'i007', 'i008', 'i341', 'i342', 'i343', 'i344', 'i345'},
    {20, 'i302', 'i316', 'i322', 'i325', 'i330', 'i332', 'i304', 'i310', 'i320'},
    {100, 'i145', 'i217', 'i177', 'i153', 'i123', 'i141', 'i215', 'i188', 'i155', 'i202', 'i161', 'i220', 'i226', 'i184', 'i138', 'i327', 'i230', 'i256', 'i250', 'i252', 'i254', 'i272', 'i282', 'i308', 'i306', 'i209'},
}

local rewardItem_3 = {
    {3, 'i132', 'i134', 'i263'},
    {5, 'i340', 'i007', 'i008', 'i341', 'i342', 'i343', 'i344', 'i345'},
    {50, 'i302', 'i316', 'i322', 'i325', 'i330', 'i332', 'i304', 'i310', 'i320'},
    {100, 'i145', 'i217', 'i177', 'i153', 'i123', 'i141', 'i215', 'i188', 'i155', 'i202', 'i161', 'i220', 'i226', 'i184', 'i138', 'i327', 'i230', 'i256', 'i250', 'i252', 'i254', 'i272', 'i282', 'i308', 'i306', 'i209'},
}   

local rewardItem_4 = {
    {1, 'i132', 'i134', 'i263'},
    {2, 'i340', 'i007', 'i008', 'i341', 'i342', 'i343', 'i344', 'i345'},
    {10, 'i302', 'i316', 'i322', 'i325', 'i330', 'i332', 'i304', 'i310', 'i320'},
   -- {100, 'i129', 'i198', 'i200', 'i213', 'i114', 'i115', 'i204', 'i274', 'i119', 'i218', 'i196', 'i135', 'i228', 'i232', 'i149', 'i158', 'i173', 'i186', 'i279', 'i224', 'i179'},
}

local rewardItem_5 = {
    {2, 'i132', 'i134', 'i263'},
    {3, 'i340', 'i341', 'i342', 'i343', 'i344', 'i345', 'i007', 'i008'},
  --  {50, 'i302', 'i316', 'i322', 'i325', 'i330', 'i332', 'i304', 'i310', 'i320'},
}

local rewardItem_ALL = {rewardItem_1,rewardItem_2,rewardItem_3,rewardItem_4,rewardItem_5}

local function LuckDrawOpen_Action( ItemAllArr )
    local box_num_arr = {}
    local num_sum = 0
    for i, v in pairs(ItemAllArr) do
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
    local itemIDArr = ItemAllArr[index]
    local itemID = itemIDArr[GetRandomInt(2, #itemIDArr)]
    return itemID
end

local function SetLuckDrawRewardData(playerID,index,arr,curLv)
    
    local arr_1 = ""
    --道具是1，皮肤是2，积分是3，木头是4，魔石是5，钱是6。
    local arr_2 = 0
    local arr_3 = 1
    --皮肤或者积分
    if 1 == index then
        local skinId = ""
        for i, v in pairs(rewardSkin) do
            --DisplayTextToAll(playerID..v[2],5)
            skinId = Get_Model_Upgrade(v)
            if false == DZAPI_Has_Model(Player(playerID), GetId(skinId)) then
                arr_1 = skinId
                arr_2 = 2
                break
            end
        end
        if 2 ~= arr_2 then
            arr_1 = ""
            arr_2 = 3
            arr_3 = 150
        end
    --钥匙
    elseif 2 == index then
        arr_1 = rewardKey[GetRandomInt(1,#rewardKey)]
        arr_2 = 1
        arr_3 = 1
    --钱
    elseif 3 == index then
        arr_2 = 6
        arr_3 = curLv * 3600
    --SR
    elseif 4 == index then
        arr_1 =  "i".. GetRandomInt(Item_Tower_SR[1], Item_Tower_SR[2])
        arr_2 = 1
        arr_3 = 1
    --道具
    elseif 5 == index then
        arr_1 = LuckDrawOpen_Action(rewardItem_ALL[curLv])
        arr_2 = 1
        arr_3 = 1
    --木头
    elseif 6 == index then
        arr_2 = 4
        arr_3 = curLv * 300
    --SSR
    elseif 7 == index then
        arr_1 =  "i".. GetRandomInt(Item_Tower_SSR[1], Item_Tower_SSR[2])
        arr_2 = 1
        arr_3 = 1
    --道具
    elseif 8 == index then
        arr_1 = LuckDrawOpen_Action(rewardItem_ALL[curLv])
        arr_2 = 1
        arr_3 = 1
    --魔石
    elseif 9 == index then
        arr_1 = "i329"
        arr_2 = 5
        arr_3 = curLv * 2
    --道具
    elseif 10 == index then
        arr_1 = LuckDrawOpen_Action(rewardItem_ALL[curLv])
        arr_2 = 1
        arr_3 = 1

    --[[     arr_1 = "i609"-- "i".. GetRandomInt(Item_Tower_N[1], Item_Tower_N[2])
        arr_2 = 1
        arr_3 = 1 ]]
    end
    arr[1] = arr_1
    arr[2] = arr_2
    arr[3] = arr_3
end


local rewardKey_PuTong = {
    "i412",
    "i413"
}

local rewardItem_1_PuTong = {
    {40, 'i129', 'i198', 'i200', 'i213', 'i114', 'i115', 'i204', 'i274', 'i119', 'i218', 'i196', 'i135', 'i228', 'i232', 'i149', 'i158', 'i173', 'i186', 'i279', 'i224', 'i179'},
    {60, 'i104', 'i167', 'i165', 'i163', 'i112', 'i108', 'i191', 'i240', 'i222', 'i207', 'i238'},
}

local rewardItem_2_PuTong = {
    {10, 'i145', 'i217', 'i177', 'i153', 'i123', 'i141', 'i215', 'i188', 'i155', 'i202', 'i161', 'i220', 'i226', 'i184', 'i138', 'i327', 'i230', 'i256', 'i250', 'i252', 'i254', 'i272', 'i282', 'i308', 'i306', 'i209'},
    {30, 'i104', 'i167', 'i165', 'i163', 'i112', 'i108', 'i191', 'i240', 'i222', 'i207', 'i238'},
    {60, 'i129', 'i198', 'i200', 'i213', 'i114', 'i115', 'i204', 'i274', 'i119', 'i218', 'i196', 'i135', 'i228', 'i232', 'i149', 'i158', 'i173', 'i186', 'i279', 'i224', 'i179'},
}

local rewardItem_3_PuTong = {
    {5, 'i302', 'i316', 'i322', 'i325', 'i330', 'i332', 'i304', 'i310', 'i320'},
    {15, 'i145', 'i217', 'i177', 'i153', 'i123', 'i141', 'i215', 'i188', 'i155', 'i202', 'i161', 'i220', 'i226', 'i184', 'i138', 'i327', 'i230', 'i256', 'i250', 'i252', 'i254', 'i272', 'i282', 'i308', 'i306', 'i209'},
    {20, 'i104', 'i167', 'i165', 'i163', 'i112', 'i108', 'i191', 'i240', 'i222', 'i207', 'i238'},
    {40, 'i129', 'i198', 'i200', 'i213', 'i114', 'i115', 'i204', 'i274', 'i119', 'i218', 'i196', 'i135', 'i228', 'i232', 'i149', 'i158', 'i173', 'i186', 'i279', 'i224', 'i179'},
}   

local rewardItem_4_PuTong = {
    {2, 'i132', 'i134', 'i263'},
    {10, 'i302', 'i316', 'i322', 'i325', 'i330', 'i332', 'i304', 'i310', 'i320'},
    {15, 'i145', 'i217', 'i177', 'i153', 'i123', 'i141', 'i215', 'i188', 'i155', 'i202', 'i161', 'i220', 'i226', 'i184', 'i138', 'i327', 'i230', 'i256', 'i250', 'i252', 'i254', 'i272', 'i282', 'i308', 'i306', 'i209'},
    {20, 'i104', 'i167', 'i165', 'i163', 'i112', 'i108', 'i191', 'i240', 'i222', 'i207', 'i238'},
    {30, 'i129', 'i198', 'i200', 'i213', 'i114', 'i115', 'i204', 'i274', 'i119', 'i218', 'i196', 'i135', 'i228', 'i232', 'i149', 'i158', 'i173', 'i186', 'i279', 'i224', 'i179'},
}

local rewardItem_5_PuTong = {
    {2, 'i132', 'i134', 'i263'},
    {10, 'i302', 'i316', 'i322', 'i325', 'i330', 'i332', 'i304', 'i310', 'i320'},
    {15, 'i145', 'i217', 'i177', 'i153', 'i123', 'i141', 'i215', 'i188', 'i155', 'i202', 'i161', 'i220', 'i226', 'i184', 'i138', 'i327', 'i230', 'i256', 'i250', 'i252', 'i254', 'i272', 'i282', 'i308', 'i306', 'i209'},
}

local rewardItem_ALL_PuTong = {rewardItem_1_PuTong,rewardItem_2_PuTong,rewardItem_3_PuTong,rewardItem_4_PuTong,rewardItem_5_PuTong}

local function SetLuckDrawRewardData_PuTong(playerID,index,arr,curLv)
    
    local arr_1 = ""
    --道具是1，皮肤是2，积分是3，木头是4，魔石是5，钱是6。
    local arr_2 = 0
    local arr_3 = 1
    --皮肤或者积分
    if 1 == index then
        arr_1 = ""
        arr_2 = 3
        arr_3 = 30
    --钥匙
    elseif 2 == index then
        arr_1 = rewardKey_PuTong[GetRandomInt(1,#rewardKey_PuTong)]
        arr_2 = 1
        arr_3 = 1
    --钱
    elseif 3 == index then
        arr_2 = 6
        arr_3 = curLv * 1000
    --R
    elseif 4 == index then
        arr_1 =  "i".. GetRandomInt(Item_Tower_R[1], Item_Tower_R[2])
        arr_2 = 1
        arr_3 = 1
    --道具
    elseif 5 == index then
        arr_1 = LuckDrawOpen_Action(rewardItem_ALL_PuTong[curLv])
        arr_2 = 1
        arr_3 = 1
    --木头
    elseif 6 == index then
        arr_2 = 4
        arr_3 = curLv * 60
    --SR
    elseif 7 == index then
        arr_1 =  "i".. GetRandomInt(Item_Tower_SR[1], Item_Tower_SR[2])
        arr_2 = 1
        arr_3 = 1
    --道具
    elseif 8 == index then
        arr_1 = LuckDrawOpen_Action(rewardItem_ALL_PuTong[curLv])
        arr_2 = 1
        arr_3 = 1
    --N
    elseif 9 == index then
        arr_1 =  "i".. GetRandomInt(Item_Tower_N[1], Item_Tower_N[2])
        arr_2 = 1
        arr_3 = 1
    --道具
    elseif 10 == index then
        arr_1 = LuckDrawOpen_Action(rewardItem_ALL_PuTong[curLv])
        arr_2 = 1
        arr_3 = 1
     --[[    arr_1 = "i609"-- "i".. GetRandomInt(Item_Tower_N[1], Item_Tower_N[2])
        arr_2 = 1
        arr_3 = 1 ]]
    end
    arr[1] = arr_1
    arr[2] = arr_2
    arr[3] = arr_3
end

local PlayerLuckDrawLv = {}

local function ChangeLuckDrawItem(playerID)
    if nil == PlayerLuckDrawLv[playerID] then
        PlayerLuckDrawLv[playerID] = 0
    end
    PlayerLuckDrawLv[playerID] = PlayerLuckDrawLv[playerID] + 1
    local curLv = PlayerLuckDrawLv[playerID]
    if curLv > 5 then
        return
    end
     
    if nil == LuckDrawReward[playerID] then
        LuckDrawReward[playerID] = {}
    end
    
    for i = 1, 10, 1 do
        LuckDrawReward[playerID][i] = {} 
        if ActOpenActivity > 0 or IsDebug then
            --活动奖励
            SetLuckDrawRewardData(playerID,i,LuckDrawReward[playerID][i],curLv)
        else
            --普通转盘
            SetLuckDrawRewardData_PuTong(playerID,i,LuckDrawReward[playerID][i],curLv)
        end
    end

    local Art
    local Tip
    local Ubertip
    local falseID
    local trueID
    local rewardData = {}
    local rewardId
    local rewardType
    for i = 1, 10, 1 do
        rewardData = LuckDrawReward[playerID][i]
        rewardId = rewardData[1]
        rewardType = rewardData[2]
        --道具是1，皮肤是2，积分是3，木头是4，魔石是5，钱是6
        if 1 == rewardType then
            Art = Get_ItemData_By_ID(GetId(rewardId), "Art")
            Tip = Get_ItemData_By_ID(GetId(rewardId), "Name")
            Ubertip = Get_ItemData_By_ID(GetId(rewardId), "Ubertip")
        elseif 2 == rewardType then
            Art = Get_AbilityData_By_ID(GetId(rewardId), "Art")
            Tip = Get_AbilityData_By_ID(GetId(rewardId), "Name")
            Ubertip = Get_AbilityData_By_ID(GetId(rewardId), "Name")
        elseif 3 == rewardType then
            Art = "jifen.blp"
            Tip = SetTextColor("游戏积分")
            Ubertip = SetTextColor("游戏积分+"..rewardData[3],2)
        elseif 4 == rewardType then
            Art = "ReplaceableTextures\\CommandButtons\\BTNBundleOfLumber.blp"
            Tip = SetTextColor("木材堆")
            Ubertip = SetTextColor("木材+"..rewardData[3],2)
        elseif 5 == rewardType then
            Art = Get_ItemData_By_ID(GetId(rewardId), "Art")
            Tip = Get_ItemData_By_ID(GetId(rewardId), "Name")
            Ubertip = Get_ItemData_By_ID(GetId(rewardId), "Ubertip")
        else
            if curLv > 3 then
                Art = "BigGold.blp"
                Tip = SetTextColor("大堆金币")
            else
                Art = "SamllGold.blp"
                Tip = SetTextColor("一小袋金币")
            end
            Ubertip = SetTextColor("金币+"..rewardData[3],2)
        end
        falseID = GetId("T9"..playerID..(i - 1))
        trueID = GetId("T8"..playerID..(i - 1))
        japi.EXSetAbilityDataString(japi.EXGetUnitAbility(PlayerShop[playerID], falseID), 1, 204, Art)
        japi.EXSetAbilityDataString(japi.EXGetUnitAbility(PlayerShop[playerID], falseID), 1, 215, Tip)
        japi.EXSetAbilityDataString(japi.EXGetUnitAbility(PlayerShop[playerID], falseID), 1, 218, Ubertip)
        japi.EXSetAbilityDataString(japi.EXGetUnitAbility(PlayerShop[playerID], trueID), 1, 204, Art)
        japi.EXSetAbilityDataString(japi.EXGetUnitAbility(PlayerShop[playerID], trueID), 1, 215, Tip)
        japi.EXSetAbilityDataString(japi.EXGetUnitAbility(PlayerShop[playerID], trueID), 1, 218, Ubertip)
    end
end

local function CreateLuckDrawItem(playerID)
    local falseID
    local trueID
    for i = 0, 9, 1 do
        falseID = GetId("T9"..playerID..i)
        trueID = GetId("T8"..playerID..i)
        UnitAddAbility(PlayerShop[playerID],falseID)
        SetPlayerAbilityAvailable( Player(playerID), falseID, false )
        UnitAddAbility(PlayerShop[playerID],trueID)
    end
    ChangeLuckDrawItem(playerID)
end

--道具是1，皮肤是2，积分是3，木头是4，魔石是5，钱是6。
local function GiveReward(playerID,nowloop)
    local rewardData = LuckDrawReward[playerID][nowloop]
    if nil == rewardData then
        return
    end
    local rewardId = rewardData[1]
    local rewardType = rewardData[2]
    local rewardNum = rewardData[3]
    local worker = Player_Build_Unit[playerID + 1]
    local player = Player(playerID)
    local content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player)..SetTextColor("在活动商人-<幸运抽奖>中获得奖励：")
    if 1 == rewardType then
        local item = CreateItem(GetId(rewardId), GetUnitX(worker), GetUnitY(worker))
       -- SetItemCharges(item, Count )
        UnitAddItem( worker, item)
        content = content..Get_ItemData_By_ID(GetId(rewardId), "Name")..SetTextColor("。")
    elseif 2 == rewardType then
        DZAPI_Score_Buy_Forever_item(player, 0, rewardId)
        content = content..Get_AbilityData_By_ID(GetId(rewardId), "Name")..SetTextColor("。")
    elseif 3 == rewardType then
        DZAPI_SCROE_UPDATE(player, rewardNum)
        content = content..SetTextColor("游戏积分+"..rewardNum,2)..SetTextColor("。")
    elseif 4 == rewardType then
        SetPlayerState(player, PLAYER_STATE_RESOURCE_LUMBER, GetPlayerState(player, PLAYER_STATE_RESOURCE_LUMBER) + rewardNum)
        content = content..SetTextColor("木材+"..rewardNum,2)..SetTextColor("。")
    elseif 5 == rewardType then
        local item = CreateItem(GetId(rewardId), GetUnitX(worker), GetUnitY(worker))
        SetItemCharges(item, rewardNum )
        UnitAddItem( worker, item)
        content = content..Get_ItemData_By_ID(GetId(rewardId), "Name")..SetTextColor("x"..rewardNum,2)..SetTextColor("。")
    else
        SetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + rewardNum)
        content = content..SetTextColor("金币+"..rewardNum,2)..SetTextColor("。")
    end
    DisplayTextToAll(content, 5)
    ChangeLuckDrawItem(playerID)
    --刀圈春季战令 开心转盘
    Mall_ActivityTask_Update_Spring(Player(playerID),7,1)
end

local function LuckDraw_Loop_End(index)
    local timer = LuckDrawTimer[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    LuckDrawTimer[index] = nil
    NowNumArr[index] = nil
    MaxNumArr[index] = nil

    local nowloop = LoopNumArr[index]
    GiveReward(index,nowloop)
end

local function LuckDraw_Loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, LuckDrawTimer)
    local nowNum = NowNumArr[index]
    local maxNum = MaxNumArr[index]
    local nowloop = LoopNumArr[index]
    local maxLoop = 10
    local shop = PlayerShop[index]

    local player = Player(index) 
    if nowNum > maxNum then
        LuckDraw_Loop_End(index)
        return
    end
    
    nowNum = nowNum + 1
    NowNumArr[index] = nowNum
    local curSpeed = 1
    
    if nowNum > 120 then
        curSpeed = 8
    elseif nowNum > 100 then
        curSpeed = 6
    elseif nowNum > 80 then
        curSpeed = 4
    elseif nowNum > 60 then
        curSpeed = 3
    elseif nowNum > 40 then
        curSpeed = 2
    end
    local singleNum = math.fmod(nowNum,curSpeed)

    if 0 ~= singleNum then
        return
    end

    nowloop = nowloop + 1
    if nowloop > maxLoop then
        nowloop = 1
    end
    LoopNumArr[index] = nowloop
    
    local oldIndex = 0
    if 1 == nowloop then
        oldIndex = maxLoop
    else
        oldIndex = nowloop - 1
    end
    local oldFalseID = GetId("T9"..index..(oldIndex-1))
    local oldTrueID = GetId("T8"..index..(oldIndex-1))
    local nowFalseID = GetId("T8"..index..(nowloop-1))
    local nowTrueID = GetId("T9"..index..(nowloop-1))    
    SetPlayerAbilityAvailable( player, oldFalseID, false )
    SetPlayerAbilityAvailable( player, oldTrueID, true )
    SetPlayerAbilityAvailable( player, nowFalseID, false )
    SetPlayerAbilityAvailable( player, nowTrueID, true )
end

local function StartLuckDraw(playerID)
    local timer = LuckDrawTimer[playerID]
    if nil ~= timer then
        return
    end
    timer = CreateTimer()
    LuckDrawTimer[playerID] = timer
    MaxNumArr[playerID] = GetRandomInt(121,200)
    NowNumArr[playerID] = 0
    if nil == LoopNumArr[playerID] then
        LoopNumArr[playerID] = 1
    end
    TimerStart(timer, 0.03, true, LuckDraw_Loop)

    LuckDraw.ChangeLuckDrawNum(playerID, -1)
end

function LuckDraw.GoReward(unit)
    local playerID = GetPlayerId(GetOwningPlayer(unit))
    StartLuckDraw(playerID)
end

function LuckDraw.ChangeLuckDrawNum(playerID,value)
    if nil == PlayerLuckDrawNum[playerID] then
        PlayerLuckDrawNum[playerID] = 0
        UnitAddAbility(PlayerShop[playerID],GetId("T772"))
        SetPlayerAbilityAvailable( Player(playerID), GetId("T772"), false )
        UnitAddAbility(PlayerShop[playerID],GetId("T771"))
        UnitAddAbility(PlayerShop[playerID],GetId("T78"..playerID))
    end
    local curNum = PlayerLuckDrawNum[playerID] + value
    if curNum < 0 then
        return
    end

    if curNum > 0 then
        SetPlayerAbilityAvailable( Player(playerID), GetId("T772"), true )
        SetPlayerAbilityAvailable( Player(playerID), GetId("T771"), false )
    elseif curNum == 0 then
        SetPlayerAbilityAvailable( Player(playerID), GetId("T772"), false )
        SetPlayerAbilityAvailable( Player(playerID), GetId("T771"), true )
    end
    PlayerLuckDrawNum[playerID] = curNum

    if curNum > 5 then
        curNum = 5
    end
    local Art = "Num_" .. curNum .. ".blp"
    local skillID = GetId("T78"..playerID)
    japi.EXSetAbilityDataString(japi.EXGetUnitAbility(PlayerShop[playerID], skillID), 1, 204, Art)
end

function LuckDraw.ChooseShop(shop, player)
    if LuckDraw.Shop ~= shop then
        return
    end
    if(GetLocalPlayer() == player) then
        ClearSelection()
        SelectUnit(PlayerShop[GetPlayerId(player)], true)
    end
end 

function LuckDraw.Init()
    local loc_X = 0
    local loc_Y = 1200
    PingMinimap(loc_X,loc_Y,5)
    LuckDraw.Shop = CreateUnit(Player(PLAYER_NEUTRAL_PASSIVE), GetId('w209'), 0, loc_Y, 270)
    --CreateDestructable(GetId("O003"), loc_X + 25, loc_Y - 50, 600, 1.5, 0)
    for i, playerID in pairs(Player_Index_Arr) do   -- CreateUnit(Player(playerID), unitID, loc, angle) 
        PlayerShop[playerID] = CreateUnit(Player(playerID), GetId('w21'..playerID), 0, loc_Y, 270)
        CreateLuckDrawItem(playerID)
        LuckDraw.ChangeLuckDrawNum(playerID,0)
    end

end