local LongZhouArr = {}
local LongZhouDamage = {}
local japi = require "jass.japi"
local durTime = 31
local number = 0
local curLv = 0
local m990_Temp1 = {}
local m990_Temp2 = {}
local m990_Temp3 = {}
local m990_Temp4 = {}

local function Create_ActBoss_By_start_to_end(locA, locB_index)
    local locB = GetRectCenter(pos_arr_monster_path[locB_index])
    local nameStr = "m990"
    local monster = CreateUnitAtLoc(Player(11), GetId(nameStr), locA, bj_UNIT_FACING)
    SetUnitUserData(monster, tonumber("10050" .. locB_index))
    SetUnitState( monster, UNIT_STATE_MANA, GetUnitState(monster, UNIT_STATE_MAX_MANA) )
	RemoveGuardPosition(monster)
    IssuePointOrderLoc(monster, "move", locB)
    CreateDamageTrig(monster, locB_index)
    RemoveLocation(locB)
    LongZhouArr[locB_index] = monster
    LongZhouDamage[locB_index] = 0
    monster = nil
end

local DamageLv = {
    {20000,40000,60000},
    {200000,400000,600000},
    {2000000,6000000,10000000},
    {8000000,15000000,20000000},
    {30000000,40000000,50000000}
}

local function m990_GetReward(playerID,damage)
    local rewardLv = 1
    local damageData = DamageLv[curLv]
    if nil == damageData then
        return
    end
    if damage > damageData[3] then
        rewardLv = 4
    elseif damage > damageData[2] then
        rewardLv = 3
    elseif damage > damageData[1] then
        rewardLv = 2
    end

    local player = Player(playerID)
    local unit = Player_Build_Unit[playerID + 1]
    if 1 == curLv then
        local number = 0
        if 4 == rewardLv then
            number = GetRandomInt(3900, 5200)
        elseif 3 == rewardLv then
            number = GetRandomInt(2600, 3900)
        elseif 2 == rewardLv then
            number = GetRandomInt(1300, 2600)
        else
            number = GetRandomInt(100, 1300)
        end
        SetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + number)
        DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您在赛龙舟活动中取得了优异的成绩，获得了|r".."|cffffcc00"..number.."金币。|r")
    elseif 2 == curLv then
        local itemStr = ""
        local itemID = ""
        local number = 0  
        if 4 == rewardLv then
            itemID = 'i003'
            itemStr = "|cffCD2626红色卡片|r"
            number = 2
        elseif 3 == rewardLv then
            itemID = 'i003'
            itemStr = "|cffCD2626红色卡片|r"
            number = 1
        elseif 2 == rewardLv then
            itemID = 'i002'
            itemStr = "|cFF66CD00橙色卡片|r"
            number = 2
        else
            itemID = 'i002'
            itemStr = "|cFF66CD00橙色卡片|r"
            number = 1
        end
        for i = 1, number, 1 do
            UnitAddItem( unit, CreateItem(GetId(itemID), GetUnitX(unit), GetUnitY(unit)))
        end
        DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您在赛龙舟活动中取得了优异的成绩，获得了|r".."|cffffcc00"..number.."张"..itemStr.."|r")
    elseif 3 == curLv then
        local itemID1 = ""
        local itemID2 = ""
        if 4 == rewardLv then
            itemID1 = "i404"
            itemID2 = "i414"
        elseif 3 == rewardLv then
            itemID1 = "i403"
            itemID2 = "i413"
        elseif 2 == rewardLv then
            itemID1 = "i402"
            itemID2 = "i412"
        else
            itemID1 = "i401"
            itemID2 = "i411"
        end
        UnitAddItem( unit, CreateItem(GetId(itemID1), GetUnitX(unit), GetUnitY(unit)))
        UnitAddItem( unit, CreateItem(GetId(itemID2), GetUnitX(unit), GetUnitY(unit)))
        DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您在赛龙舟活动中取得了优异的成绩，获得了|r".."|cffffcc00"..rewardLv.."级宝箱钥匙一套|r")
    elseif 4 == curLv then
        local number = 0
        if 4 == rewardLv then
            number = GetRandomInt(800, 1000)
        elseif 3 == rewardLv then
            number = GetRandomInt(600, 800)
        elseif 2 == rewardLv then
            number = GetRandomInt(400, 600)
        else
            number = GetRandomInt(200, 400)
        end
        SetPlayerState(player, PLAYER_STATE_RESOURCE_LUMBER, GetPlayerState(player, PLAYER_STATE_RESOURCE_LUMBER) + number)
        DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您在赛龙舟活动中取得了优异的成绩，获得了|r".."|cffffcc00"..number.."木材。|r")
    elseif 5 == curLv then
        for i = 1, rewardLv, 1 do
            UnitAddItem( unit, CreateItem(GetId("i259"), GetUnitX(unit), GetUnitY(unit)))
        end
        DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您在赛龙舟活动中取得了优异的成绩，获得了|r".."|cffffcc00神能结晶x"..rewardLv.."|r")
    end

end

local function ActBossShow_stop_mode_1()
    DestroyTimer(GetExpiredTimer())
    local actBoos
    for i,v in pairs(mon_arr) do
        actBoos = mon_arr[i]
        if GetUnitTypeId(actBoos) == GetId('m990') then
            KillUnit(actBoos)
        end
    end    
    --发奖励
    for i,v in pairs(LongZhouDamage) do
        m990_GetReward(i,v)
    end
    LongZhouArr = {}
    LongZhouDamage = {}
end

local function m990_time_end(index)
    local temp1 = m990_Temp1[index]
    local temp2 = m990_Temp2[index]
    local temp3 = m990_Temp3[index]
    local temp4 = m990_Temp4[index]
    UnitApplyTimedLife(temp1, GetId("BHwe"), 0.1)
    UnitApplyTimedLife(temp2, GetId("BHwe"), 0.1)
    UnitApplyTimedLife(temp3, GetId("BHwe"), 0.1)
    UnitApplyTimedLife(temp4, GetId("BHwe"), 0.1)
    m990_Temp1[index] = nil
    m990_Temp2[index] = nil
    m990_Temp3[index] = nil
    m990_Temp4[index] = nil
end

local function m990_SetNumber(index,unit,damageNum)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)

    --显示数字的计算
    local curNum = 120
    if curLv == 5 then
        curNum = 100000
    elseif curLv == 4 then
        curNum = 40000
    elseif curLv == 3 then
        curNum = 20000
    elseif curLv == 2 then
        curNum = 1200
    else
        curNum = 120
    end

    local speed = 100 + math.ceil(damageNum/curNum)
    if  speed > 1000 then
        speed = 1000
    end
--[[     DisplayTextToForce(GetPlayersAll(), "damageNum"..damageNum)
    DisplayTextToForce(GetPlayersAll(), "speed"..speed) ]]
    SetUnitMoveSpeed(unit, speed)

    local thousandNum = math.modf(speed/1000)
    local hundredNum = math.fmod(math.modf(speed/100),10)
    local tensNum = math.fmod(math.modf(speed/10),10)
    local singleNum = math.fmod(speed,10)
    --显示的个位数字
    local temp = m990_Temp1[index]
    if(nil == temp) then
        temp = CreateUnit( GetOwningPlayer(unit), GetId('q108'), loc_x, loc_y, 0)
        m990_Temp1[index] = temp
    end
    SetUnitAnimationByIndex(temp, singleNum)
    SetUnitPosition(temp, loc_x+40, loc_y)
    --显示的十位数字
    if 10 <= speed then
        temp = m990_Temp2[index]
        if nil == temp then
            temp = CreateUnit( GetOwningPlayer(unit), GetId('q108'), loc_x, loc_y, 0)
            m990_Temp2[index] = temp
        end
        SetUnitAnimationByIndex(temp, tensNum)
        SetUnitPosition(temp, loc_x-20, loc_y)
    end

    --显示的百位数字
    if 100 <= speed then
        temp = m990_Temp3[index]
        if nil == temp then
            temp = CreateUnit( GetOwningPlayer(unit), GetId('q108'), loc_x, loc_y, 0)
            m990_Temp3[index] = temp
        end
        SetUnitAnimationByIndex(temp, hundredNum)
        SetUnitPosition(temp, loc_x-80, loc_y)
    end

    --显示的千位数字
    if 1000 <= speed then
        temp = m990_Temp4[index]
        if nil == temp then
            temp = CreateUnit( GetOwningPlayer(unit), GetId('q108'), loc_x, loc_y, 0)
            m990_Temp4[index] = temp
        end
        SetUnitAnimationByIndex(temp, thousandNum)
        SetUnitPosition(temp, loc_x-140, loc_y)
    end

end

local function ChangeLongZhou()
    number = number + 1
    if number > durTime * 20 - 10 then
        DestroyTimer(GetExpiredTimer())
        number = 0
        for i,v in pairs(LongZhouArr) do
            m990_time_end(i)
        end
    else
        for i,v in pairs(LongZhouArr) do
            if 0 == math.fmod(number,20) then
                CreateEffAtLoc("AZ_Coco_T2_Gather.mdx", GetUnitLoc(v), 0.1, 1)
            end
            m990_SetNumber(i,v,LongZhouDamage[i])
        end
    end
end

--活动BOSS，非挑战商店BOSS。
function Trig_ActBossShow()
    if curLv >= 5 then
        return
    end
    DisplayTextToAll("|cffffcc00赛龙舟开始咯，祝大家节日快乐！！！|r", 10)
    DisplayTextToAll("|cffffcc00伤害越高，龙舟划的越快！|r", 10)
    DisplayTextToAll("|cffffcc00速度越快，奖励越丰厚！！|r", 10)
    curLv = curLv + 1
    local monTimer = CreateTimer()   
    TimerStart(monTimer, durTime, false,ActBossShow_stop_mode_1)
    local timer = CreateTimer()  
    TimerStart(timer, 0.05, true ,ChangeLongZhou)
    for i,v in pairs(Player_Index_Arr) do
        Create_ActBoss_By_start_to_end(pos_arr_monster_start[Player_Index_Arr[i]], Player_Index_Arr[i])
    end
end

function m990_BeDamage(defUnit)
    local index = IsInTable(defUnit, LongZhouArr)
    if -1 ~= index then
        LongZhouDamage[index] = LongZhouDamage[index] + japi.GetEventDamage(0)
       -- DisplayTextToForce(GetPlayersAll(), "LongZhouDamage[index]"..LongZhouDamage[index])

        japi.EXSetEventDamage(0)
    end
    
    --DisplayTextToForce(GetPlayersAll(), "1111退出")
end
