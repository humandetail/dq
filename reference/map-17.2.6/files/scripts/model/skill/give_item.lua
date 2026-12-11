
--初始高度540，总共飞行3秒，一共300次，假定重力加速度是120  540 = 270*t*t/2  t = 3 , 3/0.01 = 300
local DropFlyHeight = 500  --出发的高度
local DropGra = 3500  --数值越大，飞行时间越短
local countT = 0.01
local Gift_MaxNum_Arr = {} --奖励数量

local AtkUnit_Def_Arr = {}
local Timer_Arr = {}

local DropItem_Arr = {}
--其实定时器可以优化成一个
local DropTimer_Arr = {}
local DropT_Arr = {}
--坐标变化
local DropCountX_Arr = {}
local DropCountY_Arr = {}

local before_index_Arr = {}
local Item_Arr = {}

--奖励列表
local Drop_TempIDArr = {
        --力量    敏捷   智力   装备    
    {6,{"q136","q137","q138","q139"}},
        --金币    经验   力量   敏捷       智力
    {100,{"q131","q132","q133","q134","q135"}},
}

local DropReward_ItemArr = {
    ["q131"] = {"i031"},
    ["q132"] = {"i032"},
    ["q133"] = {"i033"},
    ["q134"] = {"i034"},
    ["q135"] = {"i035"},
    ["q136"] = {"i036"},
    ["q137"] = {"i037"},
    ["q138"] = {"i038"},
    --["q139"] = {"i101","i102"},
}
--IsItemOwned 物品被持有
local function Gift_RemoveArr(index)
    local loc
    if nil ~= Item_Arr[index] then
        for i, v in pairs(Item_Arr[index]) do
            if false == IsItemOwned(v) then
                loc = GetItemLoc(v)
                CreateEffAtLoc("Objects\\Spawnmodels\\Other\\ToonBoom\\ToonBoom.mdl", loc, 1, 1)
                RemoveItem(v)
                RemoveLocation(loc)
                loc = nil
            end
        end
        Item_Arr[index] = nil
        Timer_Arr[index] = nil
    end
end

local Double_Item_1_Drop = {
    --巨魔战将
    {2, 'i724'},
    --固定天赋书
    {5, 'i731', 'i732', 'i733', 'i734', 'i735', 'i736', 'i737', 'i738', 'i739', 'i740', 'i741', 'i742', 'i744', 'i745', 'i747', 'i748', 'i749', 'i750', 'i751', 'i752'},
    {20, 'i126', 'i133', 'i131', 'i262', 'i140', 'i143', 'i147', 'i152', 'i157','i212','i222','i228'},
    {30, 'i127', 'i104', 'i108', 'i112', 'i160', 'i163', 'i165', 'i167', 'i191','i213'},
    {40, 'i001'}
}
local Double_Item_2_Drop = {
    --巨魔战将
    {3, 'i724'},
    {5, 'i126', 'i133', 'i131', 'i262', 'i140', 'i143', 'i147', 'i152', 'i157','i283'},
    {8, 'i127', 'i104', 'i108', 'i112', 'i160', 'i163', 'i165', 'i167', 'i191'},
    {10, 'i001'},
    --固定天赋书
    {15, 'i731', 'i732', 'i733', 'i734', 'i735', 'i736', 'i737', 'i738', 'i739', 'i740', 'i741', 'i742', 'i744', 'i745', 'i747', 'i748', 'i749', 'i750', 'i751', 'i752'},
    {35, 'i001','i203','i189','i185','i178','i162','i156','i154','i152','i146','i142','i139','i221','i328'},
    {40, 'i114','i115','i119','i129','i186','i193','i198','i200','i128','i210','i216','i214'},
    {50, 'i002'}
}

local Double_Item_3_Drop = {
    {5, 'i001','i203','i189','i185','i178','i162','i156','i154','i152','i146','i142','i139','i328'},
    --巨魔战将
    {6, 'i724'},
    {8, 'i114','i115','i119','i129','i186','i193','i198','i200'},
    {10, 'i002','i217'},
    --固定天赋书
    {20, 'i731', 'i732', 'i733', 'i734', 'i735', 'i736', 'i737', 'i738', 'i739', 'i740', 'i741', 'i742', 'i744', 'i745', 'i747', 'i748', 'i749', 'i750', 'i751', 'i752'},
    {40, 'i137','i149','i158','i173','i279','i181','i180','i196'},
    {50, 'i003'}
}
local Double_Item_4_Drop = {
    {5, 'i137','i149','i158','i173','i279','i181','i180','i196'},
    {8, 'i003'},
    --巨魔战将
    {12, 'i724'},
    --固定天赋书
    {25, 'i731', 'i732', 'i733', 'i734', 'i735', 'i736', 'i737', 'i738', 'i739', 'i740', 'i741', 'i742', 'i744', 'i745', 'i747', 'i748', 'i749', 'i750', 'i751', 'i752'},
    {30, 'i501','i502','i503','i504'},
    {60, 'i123','i132','i134','i138','i141','i145','i153','i155','i161','i177','i184','i188','i202','i209','i220','i217','i215','i005','i327','i263'}
}

local function time_rate()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, DropTimer_Arr)
    local temp = DropItem_Arr[index]
    local countX = DropCountX_Arr[index]
    local countY = DropCountY_Arr[index]
    local t = DropT_Arr[index]
    t = t + countT
    DropT_Arr[index] = t
    local wight = DropFlyHeight - DropGra * t * t    
    countX = GetUnitX(temp) + countX  
    countY = GetUnitY(temp) + countY
    SetUnitFlyHeight(temp, wight, 0)
    SetUnitPositionLoc(temp, Location(countX,countY))
    local itemID
    local Item
    local before_index = before_index_Arr[index]
    if(wight <= 0 or nil == temp) then
        if(nil ~= temp) then
            SetUnitFlyHeight( temp, 0, 0.00 )
            ShowUnit( temp, false )
            local randnum
            if GetId("q139") ==  GetUnitTypeId(temp) then
                local Arr_Id = Double_Item_1_Drop
                if 15 < cur_monLv then
                    Arr_Id = Double_Item_2_Drop
                elseif 30 < cur_monLv then
                    Arr_Id = Double_Item_3_Drop
                elseif 45 < cur_monLv then
                    Arr_Id = Double_Item_4_Drop
                end

                ----------------
                local box_num_arr = {}
                local num_sum = 0
                for i, v in pairs(Arr_Id) do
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
                local itemIDArr = Arr_Id[index]
                itemID = itemIDArr[GetRandomInt(2, #itemIDArr)]
                -------------------



            else
                --生成奖励在这写
                randnum = GetRandomInt(1, GetArrRealLen(DropReward_ItemArr[StringTypeID(GetUnitTypeId(temp))]))
                itemID = DropReward_ItemArr[StringTypeID(GetUnitTypeId(temp))][randnum]
            end

            if nil ~= itemID then
                Item = CreateItem(GetId(itemID), GetUnitX(temp), GetUnitY(temp))
                AddArrAny(Item_Arr[before_index], Item)
            end
        end
        DestroyTimer(timer)
        DropItem_Arr[index] = nil
        DropTimer_Arr[index] = nil
        DropT_Arr[index] = nil
        DropCountX_Arr[index] = nil
        DropCountY_Arr[index] = nil
        before_index_Arr[index] = nil
    end 
end

local function dropItemGo(temp, before_index)
    local index = AddArrAny(DropItem_Arr, temp)
    local timer = CreateTimer()
    TimerStart(timer, countT, true, time_rate)
    DropTimer_Arr[index] = timer
    DropT_Arr[index] = 0
    before_index_Arr[index] = before_index
    local countV = GetRandomInt(800,1000)--水平飞行速度  随机的值越大飞的越远
    local countS = countV*countT
    local angle = GetRandomInt(0,360)
    DropCountX_Arr[index] = countS * math.cos(angle)
    DropCountY_Arr[index] = countS * math.sin(angle)

    SetUnitFlyHeight( temp, DropFlyHeight, 0.00 )
end

local GiftNum_Arr = {}
local function time_Gift()
    local timer = GetExpiredTimer()
    local temp
    local tempID
    local num = GetRandomInt(1,2)
    local index = IsInTable(timer, Timer_Arr)
    local player = AtkUnit_Def_Arr[index][1]
    local Def_Loc = AtkUnit_Def_Arr[index][2]
    GiftNum_Arr[index] = GiftNum_Arr[index] + 1
    if  GiftNum_Arr[index] > Gift_MaxNum_Arr[index] then
        DestroyTimer(timer)
        --Timer_Arr[index] = nil
        AtkUnit_Def_Arr[index] = nil
        Gift_MaxNum_Arr[index] = nil
        delayTimeRunFunc( Gift_RemoveArr, 2.5, {index})
        return
    end

    for i = 1, num, 1 do
        for i, v in ipairs(Drop_TempIDArr) do
            if GetRandomPro(v[1]) then
                tempID = v[2][GetRandomInt(1,#v[2])]
                break
            end
        end
        
        --这里可以决定这个奖励的类型，而且坐标还可以优化下，也不必填hero
        temp = CreateTempAndSetAbilityLv(player, Def_Loc, 0, 'T579', 1, 2, tempID )
        dropItemGo(temp, index)
    end
end

function Give_Item(player, deathUnit, GiftNum, Gift_MaxNum)
    local Drop_HostTemp = CreateTempAndSetAbilityLv(player, GetUnitLoc(deathUnit), 0, '', 1, 2, 'q140' )
    SetUnitAnimation(Drop_HostTemp, "Attack")
    local timer = CreateTimer()
    local index = AddArrAny(Timer_Arr, timer)
    AtkUnit_Def_Arr[index] = {player, GetUnitLoc(Drop_HostTemp)}
    TimerStart(timer, 0.05, true, time_Gift)
    GiftNum_Arr[index] = GiftNum
     Gift_MaxNum_Arr[index] = Gift_MaxNum
     Item_Arr[index] = {}

end


