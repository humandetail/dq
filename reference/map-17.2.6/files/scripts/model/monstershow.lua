require "scripts.model.Skill"
require "scripts.model.Fshop"
require "scripts.model.RuneRefresh"
require "scripts.model.New_year_activities"
require "scripts.model.Active_main_switch"
require "scripts.model.abyss.Abyss"
require "scripts.model.skill.J100"

--每波兵出现倒计时时间
time_of_space = 
{
    32, 32, 32, 32, 36,
    10, 32, 32, 32, 36,
    10, 32, 32, 32, 36,
    10, 32, 32, 32, 36,
    10, 32, 32, 32, 36,
    10, 32, 32, 32, 36,
    10, 32, 32, 32, 36,
    10, 32, 32, 32, 36,
    10, 32, 32, 32, 36,
    10, 32, 32, 32, 36,
    10, 32, 32, 32, 
}
--每波兵出兵持续时间（ time_of_delay_show + time_of_space 必须大于 time_of_show ）
time_of_show = 
{
    40, 40, 40, 40, 40,
    40, 40, 40, 40, 40,
    40, 40, 40, 40, 40,
    40, 40, 40, 40, 40,
    40, 40, 40, 40, 40,
    40, 40, 40, 40, 40,
    40, 40, 40, 40, 40,
    40, 40, 40, 40, 40,
    40, 40, 40, 40, 40,
    40, 40, 40, 40, 40,
    40, 40, 40, 40
}
--每波兵出兵频率
time_of_show_rate = 
{
    0.7, 0.7, 0.7, 0.7, 5, 
    0.9, 0.7, 0.7, 0.7, 5, 
    0.9, 0.7, 0.8, 0.7, 7, 
    0.7, 0.7, 0.7, 0.7, 7, 
    0.7, 0.8, 0.7, 0.7, 8,
    0.7, 0.8, 0.7, 0.7, 8,
    0.7, 0.8, 0.7, 0.7, 8,
    0.7, 0.8, 0.7, 0.7, 8,
    0.9, 0.9, 0.9, 0.9, 8,
    1.1, 1.1, 1.1, 1.1, 8,
    1.3, 1.3, 1.3, 1.3
}
--每波兵在上一波兵出现后多久倒计时
time_of_delay_show = 
{
    0, 18, 18, 18, 18, 
    72, 18, 18, 18, 18, 
    72, 18, 18, 18, 18, 
    72, 18, 18, 18, 18, 
    72, 18, 18, 18, 18,
    72, 18, 18, 18, 18,
    72, 18, 18, 18, 18,
    72, 18, 18, 18, 18,
    72, 18, 18, 18, 18,
    72, 18, 18, 18, 18,
    72, 18, 18, 18
}
--当前波数是否开启特殊关卡
cur_whether_special_Mon = false
--彩蛋波出现概率
local cd_gailv = 30
--彩蛋关卡波数
local cd_monLv_1 = 19
local cd_monLv_2 = 9
local cd_monLv_3 = 21
local cd_monLv_4 = 41
local cd_monLv_5 = 34
--local cd_monLv_6 = 29
--彩蛋波数对应怪物
local monLv_MonId = {
    [cd_monLv_1] = 'cd01',
    [cd_monLv_2] = 'cd02',
    [cd_monLv_3] = 'cd03',
    [cd_monLv_4] = 'cd04',
    [cd_monLv_5] = 'cd07',
 --   [cd_monLv_6] = 'cd09',
}


--当前波数
cur_monLv = 1
next_monLv = 1
--无尽每倒下一个玩家怪物的血量总加成
local limit_monLv = 440 --无尽最大波数
local endless_choose_lv = 500 --跳波波数
--福利关在BOSS波结束后多久出现
money_after_time = 10
--福利关持续时间
money_dur_time = 20
_timerDialog = nil
_timerMoney = nil
_BossDialog = nil
_mon_rate_trig = nil
mon_arr = {}
Mon_Mode1_0 = {}
Mon_Mode1_1 = {}
Mon_Mode1_2 = {}
Mon_Mode1_3 = {}
mon_next_pos_index = {}
mon_damage_trig_arr = {}
Player_Index_Arr = {}
--老手带新手额外增加积分名单和额外增加积分
Player_Extra_Score_Arr = {}
Extra_Score_Flag = false
--团队模式22波锁玩家无尽个数
Player_Index_Arr_Lock = {}
--双人闯关模式玩家分组
Player_Index_Arr_Double= {{}, {}}
--双人闯关模式血量倍数
Double_Modle_Life_Num = 1
--双人模式 每波怪物变异
Model_BianYi_Arr = {0, 0}
--无尽当前波数
cur_endless_lv = 0
BossStopTimer = nil
endlessType = 0
--比赛专用 出怪类型参数
Match_BOSSType = 0
Match_CommonType = 0
--个人打金大赛
GoldMatchNum = 0
--无尽参数
endlessDelay = 1
endlessRate = 2
endlessShow = 14
endlessBossShow = 10
endlessSpace = 14
endlessBossSpace = 10
--杀死肉山数量
Kill_Boss_Num = 0
local money_flag = false
local BossTime = 480
local BossComeTime = 
time_of_show[#time_of_show] + time_of_delay_show[#time_of_delay_show] + 
time_of_space[#time_of_space] + money_dur_time + money_after_time + 60

--游戏模式 0：前50波 1：无尽 2：深渊
Game_Mode = 0
--失败或胜利 0：正在游戏 1：胜利 2：失败
Game_Flag = 0
--当前波数是否出彩蛋关卡

local Monster_Skill_ID
function MonsterShow_showDialog()
    local monTimer=CreateTimer()
    --每波兵出现倒计时时间
    local timeCount = time_of_space[next_monLv]
    if(1 == Game_Mode) then
        if(0 == cur_endless_lv) then
            timeCount = 1
        else
            if(IsEndLessBos()) then
                timeCount = endlessBossSpace
            else
                timeCount = endlessSpace
            end
        end
    end
    TimerStart(monTimer, timeCount, false, MonsterShow_time_end)
    if(nil ~= _timerDialog)
    then
        DestroyTimerDialog(_timerDialog)
        _timerDialog = nil
    end
    _timerDialog = CreateTimerDialog(monTimer)
    local descStr = ""
    local contentStr = ""
    if(1 == Game_Mode) then
        contentStr = "无尽第".. (cur_endless_lv + 1) .."波"
    else
        if(IsBOSS(next_monLv)) then
            descStr = "（BOSS）"
        end
        contentStr = "第".. next_monLv .."波" .. descStr
    end
    TimerDialogSetTitle(_timerDialog, contentStr)
    TimerDialogDisplay(_timerDialog, true)
end

function MoneyShow_showDialog()
    local monTimer=CreateTimer()
    TimerStart(monTimer, money_after_time, false, MoneyShow_time_end)
    if(nil ~= _timerMoney)
    then
        DestroyTimerDialog(_timerMoney)
        _timerMoney = nil
    end
    _timerMoney = CreateTimerDialog(monTimer)
    TimerDialogSetTitle(_timerMoney, "福利波")
    TimerDialogDisplay(_timerMoney, true)
end

function BossShow_showDialog()
    local monTimer = CreateTimer()
    TimerStart(monTimer, BossComeTime, false, BOSSShow_time_end)
    if(nil ~= _BossDialog)
    then
        DestroyTimerDialog(_BossDialog)
        _BossDialog = nil
    end
    _BossDialog = CreateTimerDialog(monTimer)
    TimerDialogSetTitle(_BossDialog, "最终BOSS")
    TimerDialogDisplay(_BossDialog, true)

    local descTimer = CreateTimer()
    TimerStart(descTimer, BossComeTime - 15, false, BOSS_Desc)
end

function BOSS_Desc( )
    DestroyTimer(GetExpiredTimer())
    DisplayTextToAll("|cffffcc00最终BOSS即将来袭，请各位做好准备！|r", 15)
    DisplayTextToAll("|cffffcc00规则：|r", 15)
    DisplayTextToAll("|cffffcc001、：杀死至少一个肉山（BOSS）即可解锁无尽关卡（仅限噩梦以上模式）。|r", 15)
    DisplayTextToAll("|cffffcc002、：BOSS结算奖励：所有玩家获得杀死肉山（BOSS）数量x8000的金币。|r", 15)
end

function IsBOSS( lv )
    return 0 == math.floor( lv % 5 * 10 )
end

function GetGameLvFlag()
    local lvFlg = 1
    if(1 == GAME_LEVEL) then
        lvFlg = 0.8
    elseif(2 == GAME_LEVEL) then
        lvFlg = 1.2
    elseif(3 == GAME_LEVEL) then
        lvFlg = 1.62
    elseif(4 == GAME_LEVEL) then
        lvFlg = 2.5
    elseif(5 == GAME_LEVEL) then
        lvFlg = 2.6
    elseif(6 == GAME_LEVEL) then
        lvFlg = 2
    elseif(7 == GAME_LEVEL) then
        lvFlg = 2.5 + JiXian_LEVEL
    elseif(8 == GAME_LEVEL) then
        lvFlg = (10 + 2.5) * (1 + ((JingRui_LEVEL - 1) * 0.2))
    end
    return lvFlg
end

function MoneyShow_time_end()
    DestroyTimer(GetExpiredTimer())
    DestroyTimerDialog(_timerMoney)
--[[     --圈外boss 10%概率刷
    if 5 == GAME_ENDLESS_TYPE and 10 > GetRandomInt(0, 100)  then
        Double_Modle_Outside_Boss()
    end ]]
    _timerMoney = nil
    local monTimer=CreateTimer()
    --吃鸡模式打金按个人来
    if(1 == GAME_ENDLESS_TYPE or 3 == GAME_ENDLESS_TYPE or 4 == GAME_ENDLESS_TYPE or 5 == GAME_ENDLESS_TYPE or 6 == GAME_ENDLESS_TYPE or 7 == GAME_ENDLESS_TYPE) then
        TimerStart(monTimer, money_dur_time, false, MoneyShow_stop_mode_1)
    else
        TimerStart(monTimer, money_dur_time, false, MoneyShow_stop_mode_2)
    end
    _timerMoney = CreateTimerDialog(monTimer)
    TimerDialogSetTitle(_timerMoney, "奖励结算")
    TimerDialogDisplay(_timerMoney, true)
    --福利怪出现
    DisplayTextToAll( "|cffffcc00福利怪来啦！请玩家尽情输出，伤害越高，奖励越多！|r", 6 )
    delayTimeRunFunc(Trig_MoneyShow, 0)
    delayTimeRunFunc(Trig_MoneyShow, 0.95)
end

function MoneyShow_stop_mode_2( )
    money_flag = false
    DestroyTimer(GetExpiredTimer())
    DestroyTimerDialog(_timerMoney)
    _timerMoney = nil
    local moneyUnit
    for i,v in pairs(mon_arr) do
        moneyUnit = mon_arr[i]
        if(GetUnitTypeId(moneyUnit) == GetId('m999') or GetUnitTypeId(moneyUnit) == GetId('m998')) then
            KillUnit(moneyUnit)
        end
    end
    --福利结算
    local damage
    local player
    local playerID
    local playerDamageArr = {}
    local obj = {}
    local attiredData
    DisplayTextToAll("|cffffcc00结算奖励：|r", 10)
    for i,v in pairs(Money_Damage_Sum) do
        damage = Money_Damage_Sum[i]
        if(0 < damage) then                                                    
            playerDamageArr[#playerDamageArr + 1] = {i,damage * J100_Get_Money_Addition(i)}
        end
        Money_Damage_Sum[i] = 0
    end
    local gold = 0
    local descStr
    local goldAddCount = 1
    local damageFlg = 140000 + 260000 * (cur_monLv / 5 - 1) * (cur_monLv / 5 - 1)

    local damageFlgMin = 2000 + 2000 * (cur_monLv / 5 - 1) * (cur_monLv / 5 - 1)
    table.sort( playerDamageArr, function(a,b) return a[2] > b[2] end )
    for i,v in pairs(playerDamageArr) do
        obj = playerDamageArr[i]
        player = Player(obj[1] - 1)
        playerID = GetPlayerId(player)
        attiredData = AttiredData.GetAttiredDataByID(playerID)
        gold = (1 - damageFlg / (damageFlg + obj[2])) * (cur_monLv * 2200) + (1 - damageFlgMin / (damageFlgMin + obj[2])) * (cur_monLv * 220)
        descStr = ""
        goldAddCount = 1

        if(J100_Get_Money_Addition(obj[1]) - 1 > 0) then
            descStr = "[|cffCD2626透支加成".. (J100_Get_Money_Addition(obj[1]) - 1) * 100 .. "%。|r]"
        end
        if(CheckVIPOpenShare()) then
            goldAddCount = 1.07
        end
        if(CheckPlayerHasShopItem(obj[1] - 1, "SHOPITEM08") and CheckPlayerHasZanZhu(obj[1] - 1))then
            goldAddCount = 1.15
            --descStr = "[|cffEE7621刀圈助手加成+15%)r]"
        end
        if CheckPlayerHasShopItem(obj[1] - 1, "BOXITEM037") then
            descStr = descStr .. "[|cff66CD00致命打击加成+5%|r]"
        end
        goldAddCount = goldAddCount + attiredData.money_pro_moneyboss
        
        gold = math.floor(gold * goldAddCount)
        SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + gold )
        DisplayTextToAllAndPlay11("|cffffcc00NO." .. i .. "、|r" .. GetPlayerNameStr(player) .. "|cffffcc00：" .. "伤害|r[|cffCD2626" .. math.floor(obj[2]) .. "|r]" .. "|cffffcc00金币奖励|r[|cffEE7621" .. gold .. "|r]" .. descStr, 10)

        --刀圈春季本 第一桶金
        if (gold >= 30000) then
        Mall_ActivityTask_Update(player,5,1)
        end
        --刀圈春季本 富甲一方
        Mall_ActivityTask_Update(player,6,math.floor(gold/10000))
    end
end

local function GetMoneyFlag(cur_monLv)
    local flag = 0.1
    if(6 > cur_monLv) then
        flag = 0.55
    elseif(11 > cur_monLv) then
        flag = 0.5
    elseif(16 > cur_monLv) then
        flag = 0.45
    elseif(21 > cur_monLv) then
        flag = 0.40
    elseif(26 > cur_monLv) then
        flag = 0.34
    elseif(31 > cur_monLv) then
        flag = 0.28
    elseif(36 > cur_monLv) then
        flag = 0.22
    elseif(41 > cur_monLv) then
        flag = 0.16
    elseif(46 > cur_monLv) then
        flag = 0.12
    elseif(51 > cur_monLv) then
        flag = 0.08
    elseif(56 > cur_monLv) then
        flag = 0.04
    end
    return flag
end

function MoneyShow_stop_mode_1( )
    money_flag = false
    DestroyTimer(GetExpiredTimer())
    DestroyTimerDialog(_timerMoney)
    _timerMoney = nil
    local moneyUnit
    for i,v in pairs(mon_arr) do
        moneyUnit = mon_arr[i]
        if(GetUnitTypeId(moneyUnit) == GetId('m999') or GetUnitTypeId(moneyUnit) == GetId('m998')) then
            KillUnit(moneyUnit)
        end
    end
    --福利结算
    local damage
    local player
    --local playerDamageArr = {}
    local playerGoldArr = {}
    local obj = {}
    DisplayTextToAll("|cffffcc00结算奖励：|r", 10)

    local gold = 0
    local descStr = ""
    local attiredData
    local goldAddCount = 1
    local Gold_Damage_Flag = GetMoneyFlag(cur_monLv)
    --暂定的低保参数
    local damageFlg = 1000 + 2000 * (cur_monLv / 5 - 1) * (cur_monLv / 5 - 1)
    for i,v in pairs(Money_Damage_Sum) do
        damage = Money_Damage_Sum[i]
        if(0 < damage) then                                          
            --playerDamageArr[#playerDamageArr + 1] = {i, damage * J100_Get_Money_Addition(i)}
            obj = {i, damage * J100_Get_Money_Addition(i)}
            player = Player(obj[1] - 1)
            attiredData = AttiredData.GetAttiredDataByID(obj[1] - 1)
            --gold = math.floor(obj[2] / 21 * Gold_Damage_Flag)  + cur_monLv * 150
            --低保和奖励分开算
            gold = math.floor(obj[2] / 23 * Gold_Damage_Flag) + (1 - damageFlg / (damageFlg + obj[2])) * (cur_monLv * 180)
            if(50000 < gold) then
                gold = 50000 + (gold - 50000) * 0.6
            end
            if(100000 < gold) then
                gold = 100000 + (gold - 100000) * 0.3
            end
            if(160000 < gold) then
                gold = 160000 + (gold - 160000) * 0.1
            end
            if(210000 < gold) then
                gold = 210000 + (gold - 210000) * 0.03
            end
            if(300000 < gold) then
                gold = 300000 + (gold - 300000) * 0.01
            end
            goldAddCount = 1
            if(CheckVIPOpenShare()) then
                goldAddCount = 1.07
            end
            if(CheckPlayerHasShopItem(obj[1] - 1, "SHOPITEM08") and CheckPlayerHasZanZhu(obj[1] - 1))then
                goldAddCount = 1.15
                --descStr = "|cffEE7621(刀圈助手加成+15%)|r"
            end
            goldAddCount = goldAddCount + attiredData.money_pro_moneyboss
            gold = math.floor(gold * goldAddCount)
            playerGoldArr[#playerGoldArr + 1] = {i, obj[2],gold}
        end
        Money_Damage_Sum[i] = 0
    end
    GoldMatchNum = 0
    table.sort( playerGoldArr, function(a,b) return a[3] > b[3] end )

    if nil ~= playerGoldArr[1] then
        DZAPI_Set_Gold_Record(GetPlayerNameStr(Player(playerGoldArr[1][1] - 1)),playerGoldArr[1][3],Player(playerGoldArr[1][1] - 1))
    end

    for i,v in pairs(playerGoldArr) do
        obj = playerGoldArr[i]
        player = Player(obj[1] - 1)
        gold = obj[3]
        SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + gold )
        descStr = ""
        if(J100_Get_Money_Addition(obj[1]) - 1 > 0) then
            descStr = "[|cffCD2626透支加成".. (J100_Get_Money_Addition(obj[1]) - 1) * 100 .. "%|r]"
        end
        if CheckPlayerHasShopItem(obj[1] - 1, "BOXITEM037") then
            descStr = descStr .. "[|cff66CD00致命打击加成+5%|r]"
        end

        DisplayTextToAllAndPlay11("|cffffcc00NO." .. i .. "、|r" .. GetPlayerNameStr(player) .. "|cffffcc00：" .. "伤害|r[|cffCD2626" .. math.floor(obj[2]) .. "|r]" .. "|cffffcc00金币奖励|r[|cffEE7621" .. gold .. "|r]" .. descStr, 10)
        --刀圈春季本 第一桶金
        if (gold >= 30000) then
        Mall_ActivityTask_Update(player,5,1)
        end
        --刀圈春季本 富甲一方
        Mall_ActivityTask_Update(player,6,math.floor(gold/10000))
    end
    --打金大赛 个人模式 噩梦难度 四人
--[[     if(4 == GAME_LEVEL and 1 == GAME_ENDLESS_TYPE) then
        DisplayTextToForce(GetPlayersAll(), "|cFF66CD00温馨提示：您的团队本轮打金总数为|r".."[|cffffcc00" .. GoldMatchNum .. "|r]" )
    end ]]

end

function Trig_MoneyShow()
    -- for i,v in pairs(Player_Index_Arr) do
    --     Create_Money_By_start_to_end(pos_arr_monster_start[Player_Index_Arr[i]], Player_Index_Arr[i])
    -- end
    Create_Money_By_start_to_end(pos_arr_monster_start[0], 0)
    Create_Money_By_start_to_end(pos_arr_monster_start[1], 1)
    Create_Money_By_start_to_end(pos_arr_monster_start[2], 2)
    Create_Money_By_start_to_end(pos_arr_monster_start[3], 3)
    if(false == money_flag) then
        money_flag = true
    end
end

function Create_Money_By_start_to_end(locA, locB_index)
    local locB = GetRectCenter(pos_arr_monster_path[locB_index])
    local nameStr = "m999"
    if(money_flag) then
        nameStr = "m998"
    end
    local monster = CreateUnitAtLoc(Player(11), GetId(nameStr), locA, bj_UNIT_FACING)
    SetUnitUserData(monster, tonumber("10050" .. locB_index))
    SetUnitState( monster, UNIT_STATE_MANA, GetUnitState(monster, UNIT_STATE_MAX_MANA) )
    SetUnitState( monster, UNIT_STATE_MAX_LIFE, cur_monLv * 3800)
    SetUnitState( monster, UNIT_STATE_LIFE, cur_monLv * 3800)
    SetUnitState( monster, UNIT_STATE_MAX_MANA, cur_monLv * 400)
    SetUnitState( monster, UNIT_STATE_MANA, cur_monLv * 400)
	RemoveGuardPosition(monster)
    IssuePointOrderLoc(monster, "move", locB)
    CreateDamageTrig(monster, locB_index)
    RemoveLocation(locB)
    monster = nil
end

function MonsterShow_time_end()
    DestroyTimer(GetExpiredTimer())
    DestroyTimerDialog(_timerDialog)
    _timerDialog = nil

    --吃鸡模式  1:个人 2：团队 3:娱乐生存 4:RN大乱斗  5双人闯关模式（娱乐）
    if 1 == GAME_ENDLESS_TYPE or 3 == GAME_ENDLESS_TYPE or 4 == GAME_ENDLESS_TYPE or 5 == GAME_ENDLESS_TYPE or 6 == GAME_ENDLESS_TYPE or 7 == GAME_ENDLESS_TYPE then
        local failArr = Multiboard_CheckNum_Mode_1()
        if 5 == GAME_ENDLESS_TYPE then
            failArr = Multiboard_CheckNum_Double_Modle()
        end
        for i, v in pairs(failArr) do
            OnePlayerFailed(Player(v))
        end
    else
        if(false == Multiboard_CheckNum_Mode_2()) then
            if(1 == Game_Mode) then
                VictoryOfEveryOne()
            else
                DefeatOfEveryOne()
            end
            return
        end
    end
    

    if(1 == Game_Mode) then
        cur_endless_lv = cur_endless_lv + 1

        --比赛专用
        if(Is_Match_Mode == 1) then
            if(50 > cur_endless_lv) then
                EndLess_Damage_Reduce = 100 - 1.1 * cur_endless_lv
            elseif(70 > cur_endless_lv) then
                EndLess_Damage_Reduce = 45 - 1 * (cur_endless_lv - 50)
            elseif(90 > cur_endless_lv) then
                EndLess_Damage_Reduce = 25 - 0.8 * (cur_endless_lv - 70)
            else
                EndLess_Damage_Reduce = 9 - 0.06 * (cur_endless_lv - 90)
            end
        else
            --[[ if(100 > cur_endless_lv) then
                EndLess_Damage_Reduce = 100 - 0.6 * cur_endless_lv
            elseif(200 > cur_endless_lv) then
                EndLess_Damage_Reduce = 40 - 0.3 * (cur_endless_lv - 100)
            elseif(300 > cur_endless_lv) then
                EndLess_Damage_Reduce = 10 - 0.073 * (cur_endless_lv - 200)
            else
                EndLess_Damage_Reduce = 2.7 - 0.06 * (cur_endless_lv - 300)
            end ]]
            if(300 >= cur_endless_lv) then
                EndLess_Damage_Reduce = 100 - 0.3 * cur_endless_lv
            elseif(320 >= cur_endless_lv) then
                EndLess_Damage_Reduce = 10 - 0.25 * (cur_endless_lv - 300)
            elseif(340 >= cur_endless_lv) then
                EndLess_Damage_Reduce = 5 - 0.15 * (cur_endless_lv - 320)
            elseif(360 >= cur_endless_lv) then
                EndLess_Damage_Reduce = 2 - 0.06 * (cur_endless_lv - 340)
            else
                EndLess_Damage_Reduce = 0.8 - 0.01 * (cur_endless_lv - 360)
            end
        end

        if(limit_monLv < cur_endless_lv or 0.02 > EndLess_Damage_Reduce) then
            EndLess_Damage_Reduce = 0.02
        end
        
        --DisplayTextToAll("当前收到伤害：" .. EndLess_Damage_Reduce .. "%", 8)
        if(cur_endless_lv == endless_choose_lv) then
            Fshop_Last_Update()
            DisplayTextToAll("|cFF66CD00神秘商店已经上架了新货物（地图最上方）！这次刷新会刷新所有高级装备，需要的玩家可以前去选购！（最后一次刷新，两分钟后神秘商店消失）|r", 8)
        end
        if(Is_Match_Mode == 0) then
            if(IsEndLessBos()) then
                endlessType = GetRandomInt(1, 7)
                local DescBoss = {
                    "幻影刺客（BOSS）：具有大概率能闪避对方的攻击。",
                    "敌法师（BOSS）：有着高额的魔法抗性。",
                    "虚空假面（BOSS）：有概率全额抵挡一次伤害。",
                    "小小（BOSS）：每隔几秒可以抵挡一次指向性技能。",
                    "先知（BOSS）：会召唤树人。",
                    "潮汐猎人（BOSS）：累计受到一定伤害会清除自身所有负面BUFF。",
                    "半人马酋长（BOSS）：眩晕周围且占据10个空间，但是移速慢。"
                }
                DisplayTextToAll("|cffffcc00" .. DescBoss[endlessType] .. "|r", 10)
            else
                endlessType = GetRandomInt(1, 4)
            end
        --比赛专用  出怪类型逻辑  
        else
            if(IsEndLessBos()) then         
                Match_BOSSType = Match_BOSSType + 1
                if(Match_BOSSType >= 7) then
                    Match_BOSSType = 1
                end
            else
                Match_CommonType = Match_CommonType + 1
                if(Match_CommonType >= 5) then
                    Match_CommonType = 1
                end
            end 
        end
        --如果选择的不是第一波，就计算是否超过了10波，超过才给算无尽。
        if(1 ~= endless_choose_lv) then
            if(endless_choose_lv + 10 <= cur_endless_lv) then
                for i, v in pairs(Player_Index_Arr) do
                    UpdatePlayerDzapiData(v)
                end
                if(endless_choose_lv + 10 == cur_endless_lv) then
                    for i, v in pairs(Player_Index_Arr) do
                        DisplayTextToPlayer(Player(v), 0, 0, "|cffffcc00恭喜你通过" .. (endless_choose_lv + 10) .. "波，从现在起开始计算无尽分存档。|r")
                    end
                end
            end
        else
            for i, v in pairs(Player_Index_Arr) do
                UpdatePlayerDzapiData(v)
            end
        end
    else
        cur_monLv = next_monLv
        --BOSS随机光环
        Monster_Skill_ID = GetRandomInt( 1, 4 )
        --最终BOSS前两波提前预告
        if(cur_monLv == #time_of_show - 1 and 5 ~= GAME_ENDLESS_TYPE ) then
            BossShow_showDialog()
        end
        
    end
    delayToStopMon()
    next_monster_time()
    --怪物出现
    Trig_monsterShow()
end

function BOSSShow_time_end()
    DestroyTimer(GetExpiredTimer())
    DestroyTimerDialog(_BossDialog)
    _BossDialog = nil
    if(1 == GAME_ENDLESS_TYPE or 3 == GAME_ENDLESS_TYPE or 4 == GAME_ENDLESS_TYPE or 6 == GAME_ENDLESS_TYPE or 7 == GAME_ENDLESS_TYPE) then
        local failArr = Multiboard_CheckNum_Mode_1()
        for i, v in pairs(failArr) do
            OnePlayerFailed(Player(v))
        end
    else
        if(false == Multiboard_CheckNum_Mode_2()) then
            DefeatOfEveryOne()
            return
        end
    end

    cur_monLv = #time_of_show + 1
    TimeToStopBOSS()
    --肉山就不給光环
    Monster_Skill_ID = 0

    --重置透支点
    J100_Reset_Monster_Addition()

    --最终BOSS出现
    Trig_monsterShow_Act()

    --新年任务(团队里有小于5级的新人并且坚持到55波肉山)
    local flag = false
    for i, v in pairs(Player_Index_Arr) do
        if(6 > DZAPI_GetPlayerLv(Player(v))) then
            flag = true
            break
        end
    end
end

function IsEndLessBos()
    if(0 == math.floor( cur_endless_lv % 10 * 10 )) then
        return true
    end
    return false
end

function EndLessTypeTeamRun(path_index, unit)
    if(1 ~= Game_Mode or 2 ~= GAME_ENDLESS_TYPE or 1 == GetArrRealLen(Player_Index_Arr_Lock)) then
        return
    end
    if(7 ~= path_index and 10 ~= path_index and 19 ~= path_index and 16 ~= path_index) then
        return
    end
    local randomArr = {}
    local chooseArr = {}
    local Pindex
    if(7 == path_index) then
        randomArr = {1, 2, 3}
    elseif(10 == path_index) then
        randomArr = {0, 2, 3}
    elseif(19 == path_index) then
        randomArr = {0, 1, 3}
    elseif(16 == path_index) then
        randomArr = {0, 1, 2}
    end
    for i, v in pairs(Player_Index_Arr_Lock) do
        for j, k in pairs(randomArr) do 
            if(k == v) then
                chooseArr[#chooseArr + 1] = k
            end
        end
    end
    Pindex = chooseArr[GetRandomInt(1, #chooseArr)]
    SetUnitPositionLoc(unit, pos_arr_monster_start[Pindex])
    SetUnitUserData(unit, tonumber("10050" .. Pindex))
    local point = GetRectCenter(pos_arr_monster_path[Pindex])
    IssuePointOrderLoc(unit, "move", point)
    RemoveLocation(point)
    return
end

function Trig_monsterShow_Act()
    --团队模式下的无尽按照之前22波锁定的玩家个数
    if(1 == Game_Mode and 2 == GAME_ENDLESS_TYPE) then
        for i,v in pairs(Player_Index_Arr_Lock) do
            Create_Unit_By_start_to_end(pos_arr_monster_start[Player_Index_Arr_Lock[i]], Player_Index_Arr_Lock[i])
        end
    elseif 5 == GAME_ENDLESS_TYPE then
        for i,tab in pairs(Player_Index_Arr_Double) do
            for n,playerid in pairs(tab) do
                if 1 == i then
                    Create_Unit_By_start_to_end(pos_arr_monster_start[0], 0)
                else
                    Create_Unit_By_start_to_end(pos_arr_monster_start[2], 2)   
                end
                break
            end

--[[             if  0 == v or 1 == v and 1 ~= Double_Arr[1] then
                Create_Unit_By_start_to_end(pos_arr_monster_start[0], 0)
                Double_Arr[1] = 1
            elseif  2 == v or 3 == v and 1 ~= Double_Arr[2] then
                Create_Unit_By_start_to_end(pos_arr_monster_start[3], 3)
                Double_Arr[2] = 1
            end ]]
        end
    else
        for i,v in pairs(Player_Index_Arr) do
            Create_Unit_By_start_to_end(pos_arr_monster_start[Player_Index_Arr[i]], Player_Index_Arr[i])
        end
    end
end
function Trig_monsterShow()
    --活动相关 活动总开关-波数
    Active_Main_Wave()

	_mon_rate_trig = CreateTrigger()
    --call DisableTrigger(trig)
    local timeCount = time_of_show_rate[cur_monLv]
    --无尽BOSS
    if(1 == Game_Mode and IsEndLessBos()) then
        Trig_monsterShow_Act()
        return
    elseif(1 == Game_Mode) then
        timeCount = endlessRate
    end
    Model_BianYi_Arr = {0, 0}
    --出怪前判断下是不是彩蛋波数
    if cd_monLv_1 == cur_monLv and cd_gailv >= GetRandomInt(1, 100) then
        cur_whether_special_Mon = true
        DisplayTextToAll("|cFFF00000育母蜘蛛发生了危险的变异，开始变得极度不稳定|r",5)
    elseif cd_monLv_2 == cur_monLv and cd_gailv >= GetRandomInt(1, 100) then
        cur_whether_special_Mon = true
    elseif cd_monLv_3 == cur_monLv and cd_gailv >= GetRandomInt(1, 100) then
        cur_whether_special_Mon = true
    elseif cd_monLv_4 == cur_monLv and cd_gailv >= GetRandomInt(1, 100) then
        cur_whether_special_Mon = true
    elseif cd_monLv_5 == cur_monLv and cd_gailv >= GetRandomInt(1, 100) then
        cur_whether_special_Mon = true
--[[     elseif cd_monLv_6 == cur_monLv and  99 >= GetRandomInt(1, 100) then
        cur_whether_special_Mon = true ]]
    end

	TriggerRegisterTimerEventPeriodic(_mon_rate_trig, timeCount)
    TriggerAddAction(_mon_rate_trig, Trig_monsterShow_Act)
    --吃鸡模式 
    if 3 == GAME_ENDLESS_TYPE then
        if 15 == cur_monLv then
            LiveModel_Shop_Show()
        end
        --吃鸡模式出兵  
        if(20 <= cur_monLv and cur_monLv < 55) then
            LiveModel_Monster_Show()
        end

        if(20 == cur_monLv or 25 == cur_monLv or 30 == cur_monLv or 35 == cur_monLv or 40 == cur_monLv or 45 == cur_monLv or 50 == cur_monLv ) then
            for i,v in pairs(Player_Index_Arr) do
                J100_Change(Player(v))
            end
        end
    end
    if 5 == GAME_ENDLESS_TYPE and IsBOSS(cur_monLv) then
        local unit
        for i,tab in pairs(Player_Index_Arr_Double) do
            unit = nil
            for n,m in pairs(tab) do
                unit = Player_Build_Unit[m + 1]
                if nil ~= unit and 20 > J100Double_Get_TouZhiDian(m + 1)  then
                    J100_Action(unit)
                    delayTimeRunFunc( J100_Action, 0.3, {unit})
                end
                break
            end
        end
    end
    --英雄皮肤图鉴
    if(1 == cur_monLv)then
        for i,v in pairs(Player_Build_Box) do
            UnitAddAbility(v, GetId('S800'))
            UnitMakeAbilityPermanent( v, true, GetId("S800") )
        end
    end
    --赞助特权
    if(10 == cur_monLv or 20 == cur_monLv or 30 == cur_monLv or 40 == cur_monLv) then
        --工人天赋升级
        WAbility_Up_Lv()
        local playerArr = GetPlayerArrZanZhu()
        local unit = nil
        local playerID
        local itemID
        local itemStr
        for i, v in pairs(playerArr) do
            playerID = GetPlayerId(v)
            itemID = 'i003'
            itemStr = "|cffCD2626红色卡片|r"
            unit = Player_Build_Unit[playerID + 1]
            if((30 == cur_monLv or 40 == cur_monLv) and CheckPlayerHasShopItem(playerID, "SHOPITEM08"))then
                itemID = 'i005'
                if(0 < GetUnitAbilityLevel(unit, GetId('B081'))) then
                    itemStr = "|cff696969黑色卡片|r"
                end
            end
            if(nil ~= unit) then
                UnitAddItem( unit, CreateItem(GetId(itemID), GetUnitX(unit), GetUnitY(unit)) )
                DisplayTextToAll("|cffffcc00赞助特权发放|r" .. itemStr .. "|cffffcc00给玩家|r" .. GetPlayerNameStr(v), 5)
            end
        end
    end
    --小助手
    if(5 == cur_monLv) then
        for i, v in pairs(Player_Index_Arr) do
            if(CheckPlayerHasGiftPackage(v)) then
                unit = Player_Build_Unit[GetPlayerId(Player(v)) + 1]
                UnitAddItem( unit, CreateItem(GetId('i001'), GetUnitX(unit), GetUnitY(unit)))
				DisplayTextToPlayer(Player(v), 0, 0, "|cFF66CD00您获得了新手礼包赠与的一张蓝色卡片|r")
            end
        end
    end
    if(10 == cur_monLv or 15 == cur_monLv or 20 == cur_monLv) then
        for i, v in pairs(Player_Index_Arr) do
            if(CheckPlayerHasGiftPackage(v)) then
                unit = Player_Build_Unit[GetPlayerId(Player(v)) + 1]
                UnitAddItem( unit, CreateItem(GetId('i002'), GetUnitX(unit), GetUnitY(unit)))
				DisplayTextToPlayer(Player(v), 0, 0, "|cFF66CD00您获得了新手礼包赠与的一张橙色卡片|r")
            end
        end
    end
    -- if 21 == cur_monLv then
    --     for i, v in pairs(Player_Index_Arr) do
    --         if CheckPlayerHasShopItem(v, "BOXITEM040") then
    --             unit = Player_Build_Unit[GetPlayerId(Player(v)) + 1]
    --             UnitAddItem( unit, CreateItem(GetId('i298'), GetUnitX(unit), GetUnitY(unit)))
	-- 			DisplayTextToPlayer(Player(v), 0, 0, "|cFF66CD00您获得了挑战装备自选宝箱|r")
    --         end
    --     end
    -- end
    if(25 == cur_monLv) then
        for i, v in pairs(Player_Index_Arr) do
            if(CheckPlayerHasGiftPackage(v)) then
                unit = Player_Build_Unit[GetPlayerId(Player(v)) + 1]
                UnitAddItem( unit, CreateItem(GetId('i149'), GetUnitX(unit), GetUnitY(unit)))
				DisplayTextToPlayer(Player(v), 0, 0, "|cFF66CD00您获得了新手礼包赠与的一个冰霜之眼|r")
            end
        end
    end
    if(30 == cur_monLv) then
        --熟练度增加
        DZAPI_Add_HeroExp_AllNum()
        --DZAPI_AllHero_AddExp()
        local random = GetRandomInt( 1, 100 )
        for i, v in pairs(Player_Index_Arr) do
            if(CheckPlayerHasGiftPackage(v)) then
                if(50 >= random)then
                    unit = Player_Build_Unit[GetPlayerId(Player(v)) + 1]
                    UnitAddItem( unit, CreateItem(GetId('i154'), GetUnitX(unit), GetUnitY(unit)))
                    DisplayTextToPlayer(Player(v), 0, 0, "|cFF66CD00您获得了新手礼包赠与的一个斯嘉蒂之眼制作书|r")
                else
                    unit = Player_Build_Unit[GetPlayerId(Player(v)) + 1]
                    UnitAddItem( unit, CreateItem(GetId('i156'), GetUnitX(unit), GetUnitY(unit)))
                    DisplayTextToPlayer(Player(v), 0, 0, "|cFF66CD00您获得了新手礼包赠与的一个西瓦的守护制作书|r")
                end
            end
        end
    end
    if(10 == cur_monLv or 20 == cur_monLv or 30 == cur_monLv or 40 == cur_monLv or 50 == cur_monLv) then
        if 10 == cur_monLv then
            LuckDraw.Init()
        end
        for i, v in pairs(Player_Index_Arr) do
            LuckDraw.ChangeLuckDrawNum(v,1)
        end
        DisplayTextToAll(SetTextColor("您又坚持了10波，开心转盘处的抽奖次数+1，加油！",2), 5)
    end
--[[     if(12 == cur_monLv or 22 == cur_monLv or 32 == cur_monLv or 42 == cur_monLv or 52 == cur_monLv) then
        delayTimeRunFunc(Trig_ActBossShow, 0)
    end ]]

    if(11 == cur_monLv or 21 == cur_monLv or 31 == cur_monLv or 41 == cur_monLv) then
        --人口增加
        Add_Player_Food(30 + (cur_monLv - 1) / 10 * 20)
        --增加双人模式变异怪礼物数量
        if 5 == GAME_ENDLESS_TYPE then
            Gift_MaxNum = Gift_MaxNum + 1
        end
    end
    if 5 ~= GAME_ENDLESS_TYPE then
        if(11 == cur_monLv) then
            ShowBossshop()
        elseif(54 == cur_monLv) then
            ShopBOSS_Clear()
        end
    end
    local OpenLv = 15
    -- if(1 == GAME_ENDLESS_TYPE or 3 == GAME_ENDLESS_TYPE or 4 == GAME_ENDLESS_TYPE or 5 == GAME_ENDLESS_TYPE or 6 == GAME_ENDLESS_TYPE or 7 == GAME_ENDLESS_TYPE) then
    --     OpenLv = 20
    -- else
    --     OpenLv = 25
    -- end
    --变强资格商店
    if(OpenLv == cur_monLv) then
        PingMinimap(0,-4400,5)
        DisplayTextToAll("|cFF66CD00变强资格商店已经开启R塔兑换（地图最下方）！还没解锁技能“变强资格”的玩家可以前去兑换！|r", 5)
       
        -- RemoveUnit(Rshop4)
        DestroyTextTag(Text_Rshop4)

        -- ShowRshop()
    end
    --神秘商店
    if(21 == cur_monLv ) then
        DisplayTextToAll("|cFF66CD00神秘商店已经开启（地图最上方）！需要高级装备的玩家可以前去选购！|r", 5)
        
        RemoveUnit( Fshop_1 )
        DestroyTextTag( Text_Fshop )
      --  RemoveUnit( Pshop1_1 )
       -- DestroyTextTag( Text_Pshop1_1 )

        ShowFshop()
        Reset_Fshop()
    end
    --积分神秘商店
    if(35 == cur_monLv ) then
        DisplayTextToAll("|cffffcc00积分神秘商店已经开启（地图最上方）！需要高级装备的玩家可以前去选购！每局限定购买一件，消耗150积分。|r", 10)

       RemoveUnit( JiFenItemshop_1 )
       DestroyTextTag( Text_JiFenItemshop_1 )

        ShowUnit( JiFenItemshop, true )
        ShowUnit( JiFenItemshop2, true )
    end
    --团队锁无尽玩家
    if(22 == cur_monLv and 2 == GAME_ENDLESS_TYPE) then
        DIAPI_CSCORE_ALREADY = true
        for i,v in pairs(Player_Index_Arr) do
            Player_Index_Arr_Lock[i] = v
            DZAPI_CSCORE_SET1(v)
        end
        if(1 == GAME_MODE_CHOOSE) then
            DisplayTextToAll("|cffffcc00系统：无尽玩家数已被锁定，提前退出的玩家无尽中出怪口依旧出怪（团队模式）！|r", 10)
        end
    end
    --撒礼物活动
    if ActOpenActivity >= 7  then
        if 11 == cur_monLv or 21 == cur_monLv or 31 == cur_monLv or 41 == cur_monLv then
            delayTimeRunFunc(Create_Santa_Claus, 2)
            -- DisplayTextToAll("|cffffcc00端午彩蛋：龙舟出现在外圈抛洒礼物，快去捡起你的礼物吧！|r", 10)
            -- DisplayTextToAll("|cffffcc00万圣彩蛋：吉安娜出现在外圈抛洒礼物，快去捡起你的礼物吧！|r", 10)
            -- DisplayTextToAll("|cff5CACEE圣诞节彩蛋：圣诞老人驾驶麋鹿车出现在外圈抛洒礼物，快去捡起你的圣诞礼物吧！|r", 10)
            DisplayTextToAll("|cffff2c2c新年彩蛋：年兽出现在外圈抛洒礼物，快去捡起你的新年礼物吧！|r", 10)
            DisplayTextToAll("|cffff2c2c新年彩蛋：年兽出现在外圈抛洒礼物，快去捡起你的新年礼物吧！|r", 10)
            DisplayTextToAll("|cffff2c2c新年彩蛋：年兽出现在外圈抛洒礼物，快去捡起你的新年礼物吧！|r", 10)
        end
     end
    --刷新神秘商店
    if(26 == cur_monLv or 31 == cur_monLv or 36 == cur_monLv or 41 == cur_monLv or 46 == cur_monLv or  51 == cur_monLv or 52 == cur_monLv or 53 == cur_monLv or 54 == cur_monLv) then
        Reset_Fshop()
        DisplayTextToAll("|cFF66CD00神秘商店已经上架了新货物（地图最上方）！需要高级装备的玩家可以前去选购！|r", 5)
    end
    if(11 == cur_monLv or 16 == cur_monLv or 21 == cur_monLv or 26 == cur_monLv or 
      31 == cur_monLv or 36 == cur_monLv or 41 == cur_monLv or 46 == cur_monLv) then
        J100_Add()
    end
    if(12 == cur_monLv or 17 == cur_monLv or 22 == cur_monLv or 27 == cur_monLv or 
    32 == cur_monLv or 37 == cur_monLv or 42 == cur_monLv or 47 == cur_monLv) then
        J100_Remove()
    end
    if 36 == cur_monLv then
        SHOP_SSR_LIMIT = SHOP_SSR_LIMIT + 1
    end
    if 41 == cur_monLv then
        SHOP_SSR_LIMIT = SHOP_SSR_LIMIT + 1
    end
    TaskReward_Item_Show(cur_monLv)
    TaskReward_Item_Get(cur_monLv)
    Trig_monsterShow_Act()
    --刀圈夏季本 守线王者
    for i,v in pairs(Player_Index_Arr) do
        if(54 == cur_monLv and J100_TouZhiDian_Arr[GetPlayerId(Player(v)) + 1] > 0)then
            Mall_ActivityTask_Update_Summer(Player(v),2,1)
        end
    end
end

function JX_AddDef(monster)
    local num = JiXian_LEVEL
    if MapData.MaxJiXian < num then
        num = MapData.MaxJiXian
    end
    SetUnitState( monster, ConvertUnitState(0x20), math.floor( GetUnitState(monster, ConvertUnitState(0x20)) * (1 + num * 0.05 )) )
    UnitAddAbility(monster, GetId("N172"))
    UnitMakeAbilityPermanent( monster, true, GetId("N172") )
end

function JR_AddDef(monster)
    local num = JingRui_LEVEL
    SetUnitState( monster, ConvertUnitState(0x20), math.floor( GetUnitState(monster, ConvertUnitState(0x20)) * (1 + num * 0.05 )) )
    UnitAddAbility(monster, GetId("N172"))
    UnitMakeAbilityPermanent( monster, true, GetId("N172") )
end


function Create_Unit_By_start_to_end(locA, locB_index)
    local locB = GetRectCenter(pos_arr_monster_path[locB_index])
    local monName = ""
    if(1 == Game_Mode) then
        if(Is_Match_Mode == 0) then
            if(IsEndLessBos()) then
                monName = "mw1" .. endlessType
            else
                monName = "mw0" .. endlessType
            end
        --比赛专用 出怪类型逻辑
        else
            if(IsEndLessBos()) then
                monName = "mw1" .. Match_BOSSType
            else
                monName = "mw0" .. Match_CommonType
            end
        end
    elseif(#time_of_show < cur_monLv) then
        monName = "mBOS"
    else
        local stringCurLv = tostring(cur_monLv)
        if(2 > string.len(stringCurLv)) then
            stringCurLv = "00"..stringCurLv
        elseif(3 > string.len(stringCurLv)) then
            stringCurLv = "0"..stringCurLv
        end
        local nameStr = "m"
        monName = nameStr.. stringCurLv
    end
    --------------------彩蛋波--------------------
    if cur_whether_special_Mon and cd_monLv_1 == cur_monLv then
        monName = monLv_MonId[cur_monLv]
    elseif cur_whether_special_Mon and cd_monLv_2 == cur_monLv then
        monName = monLv_MonId[cur_monLv]
    elseif cur_whether_special_Mon and cd_monLv_3 == cur_monLv then
        monName = monLv_MonId[cur_monLv]
    elseif cur_whether_special_Mon and cd_monLv_4 == cur_monLv then
        monName = monLv_MonId[cur_monLv]
    elseif cur_whether_special_Mon and cd_monLv_5 == cur_monLv then
        monName = monLv_MonId[cur_monLv]
--[[     elseif cur_whether_special_Mon and cd_monLv_6 == cur_monLv then
        monName = monLv_MonId[cur_monLv] ]]
    end
    

    ----------------------------------------
    local monster = CreateUnitAtLoc(Player(11), GetId(monName), locA, bj_UNIT_FACING)
    --local monster = CreateUnitAtLoc(Player(11), GetId('M010'), locA, bj_UNIT_FACING)
    SetUnitUserData(monster, tonumber("10050" .. locB_index))
    SetUnitState( monster, UNIT_STATE_MANA, GetUnitState(monster, UNIT_STATE_MAX_MANA) )
    if(0 == Kill_Boss_Num and IsBOSS(cur_monLv)) then
        if(0 < Monster_Skill_ID) then
            UnitSetUsesAltIcon(monster, true)
            local skillID = "N50" .. Monster_Skill_ID
            UnitAddAbility( monster, GetId(skillID) )
            SetUnitAbilityLevel(monster, GetId(skillID), math.floor(cur_monLv / 5))
        end
        --[[ local bosLv = math.floor(cur_monLv / 5)
        if(1 < bosLv) then
            SetHeroLevel(monster, bosLv, false)
        end ]]
    end
    if(1 == Game_Mode) then
        local add_Def = 1.4
        --比赛专用  护甲每次+10
        if(Is_Match_Mode == 1) then
            add_Def = 10
        end
        local endlessDef = 48 + cur_endless_lv * add_Def
        if(500 < endlessDef) then
            endlessDef = 500
        end
        local lifeFlag = 6600
        local magaFlag = 2000
        if(UnitIsHero(monster)) then
            endlessDef = 98 + cur_endless_lv * add_Def
            if(700 < endlessDef) then
                endlessDef = 700
            end
            lifeFlag = 18000
            magaFlag = 8000
            local skillID
            if(1 == GAME_ENDLESS_TYPE) then
                lifeFlag = lifeFlag * 0.8
                skillID = "N508"
                UnitAddAbility( monster, GetId(skillID) )
            elseif(2 == GAME_ENDLESS_TYPE) then
                skillID = "N50" .. GetRandomInt(7, 8)
                UnitAddAbility( monster, GetId(skillID) )
            end
        end
        --比赛专用  血量和魔法值X7
        if(Is_Match_Mode == 1) then
            lifeFlag = lifeFlag * 7
            magaFlag = magaFlag * 7
        end
        if(2 == GAME_ENDLESS_TYPE) then
            local teamLv = 1.5
            teamLv = teamLv - GetArrRealLen(Player_Index_Arr) * 0.1
            lifeFlag = lifeFlag * teamLv
            magaFlag = magaFlag * teamLv
        end
        --团队模式的普通怪物计数 +2 第七赛季
    --[[     UnitAddAbility(monster,GetId("T407"))
        UnitMakeAbilityPermanent( monster, true, GetId("T407"))
 ]]
        SetUnitState( monster, UNIT_STATE_MAX_MANA, 800 + cur_endless_lv * magaFlag * 0.8)
        SetUnitState( monster, UNIT_STATE_MANA,     800 + cur_endless_lv * magaFlag * 0.8)
        SetUnitState( monster, UNIT_STATE_MAX_LIFE, 5000 + cur_endless_lv * lifeFlag )
        SetUnitState( monster, UNIT_STATE_LIFE,     5000 + cur_endless_lv * lifeFlag )
        SetUnitState( monster, ConvertUnitState(0x20), endlessDef)
    else
        local lvFlg = GetGameLvFlag()
        SetUnitState( monster, UNIT_STATE_MAX_MANA, GetUnitState(monster, UNIT_STATE_MAX_MANA) * lvFlg)
        SetUnitState( monster, UNIT_STATE_MANA,     GetUnitState(monster, UNIT_STATE_MAX_MANA))
        --透支点
        local touZhi_Num = 1
        local Damage_Reduce_Lv = J100_Get_Monster_Damage_Reduce(locB_index + 1)
        if(UnitIsHero(monster)) then
            if(IsShopBoss(monster))then
                touZhi_Num = 1
            else
                touZhi_Num = (J100_Get_Monster_Addition(locB_index + 1) - 1 )/2 + 1
                if(Damage_Reduce_Lv > 0) then
                    UnitAddAbility(monster,GetId("T202"))
                    UnitMakeAbilityPermanent( monster, true, GetId("T202"))
                    SetUnitAbilityLevel(monster, GetId("T202"),math.floor(Damage_Reduce_Lv/3))
                    SetUnitState( monster, ConvertUnitState(0x20), GetUnitState(monster, ConvertUnitState(0x20)) * (1 + J100_Get_Monster_HuJia_Add(locB_index + 1)/2))
                end
            end
        else
            touZhi_Num = J100_Get_Monster_Addition(locB_index + 1)
            if(Damage_Reduce_Lv > 0) then
                UnitAddAbility(monster,GetId("T202"))
                UnitMakeAbilityPermanent( monster, true, GetId("T202"))
                SetUnitAbilityLevel(monster, GetId("T202"),Damage_Reduce_Lv)
                SetUnitState( monster, ConvertUnitState(0x20), GetUnitState(monster, ConvertUnitState(0x20)) * (1 + J100_Get_Monster_HuJia_Add(locB_index + 1)))
            end
        end
        local BianYiData = 1
        if 5 == GAME_ENDLESS_TYPE then
            local index_Arr = 1
            if 2 == locB_index then
                index_Arr = 2
            end
            if 0 == Model_BianYi_Arr[index_Arr] and 1 >= GetRandomInt(1, 100) then
                BianYiData =  3
                local scaleFlag = Get_UnitData_By_ID(GetId(monName), "modelScale") * 2.5
                SetUnitScale(monster,scaleFlag,scaleFlag,scaleFlag )
                Model_BianYi_Arr[index_Arr] = 1
                --给变异怪添加标识
                UnitAddAbility(monster,GetId("N171"))
                UnitMakeAbilityPermanent( monster, true, GetId("N171"))
                UnitAddAbility(monster,GetId("N577"))
                UnitMakeAbilityPermanent( monster, true, GetId("N577"))

            end
        end
        SetUnitState( monster, UNIT_STATE_MAX_LIFE, GetUnitState(monster, UNIT_STATE_MAX_LIFE) * lvFlg * touZhi_Num * Double_Modle_Life_Num * BianYiData )
        SetUnitState( monster, UNIT_STATE_LIFE,     GetUnitState(monster, UNIT_STATE_MAX_LIFE))
        if(monName == "mBOS") then
            local playerNum = GetArrRealLen(Player_Index_Arr)
            SetUnitState( monster, UNIT_STATE_MAX_LIFE, GetUnitState(monster, UNIT_STATE_MAX_LIFE) - (4 - playerNum) * 600000 * lvFlg )
            SetUnitState( monster, UNIT_STATE_LIFE,     GetUnitState(monster, UNIT_STATE_MAX_LIFE))
            SetUnitState( monster, ConvertUnitState(0x20), GetUnitState(monster, ConvertUnitState(0x20)) - (4 - playerNum) * 130 * lvFlg )
        end
    end
    --极限模式加护甲魔抗
    if 6 == GAME_ENDLESS_TYPE then
        JX_AddDef(monster)
    end
    --精锐模式加护甲魔抗
    if 7 == GAME_ENDLESS_TYPE then
        JR_AddDef(monster)
    end
    


    CheckAbiltity(monster)
	RemoveGuardPosition(monster)
    IssuePointOrderLoc(monster, "move", locB)
    CreateDamageTrig(monster, locB_index)
    RemoveLocation(locB)
	monster = nil
end

function TimeToStopBOSS( )
    BossStopTimer = CreateTimer()
    TimerStart(BossStopTimer, BossTime, false, BOSS_Over_Hander)
    if(nil ~= _BossDialog)
    then
        DestroyTimerDialog(_BossDialog)
        _BossDialog = nil
    end
    _BossDialog = CreateTimerDialog(BossStopTimer)
    TimerDialogSetTitle(_BossDialog, "剩余时间")
    TimerDialogDisplay(_BossDialog, true)
    
    for i, v in pairs(Player_Index_Arr) do
        if(1 == GAME_ENDLESS_TYPE) then
            DZAPI_CSCORE_SET5(v)
        end
    end
end

local EndLess_Lv_Dialg = {}
local endLess_timer_dialog
local endless_Choose_Count = 0
local endless_Choose_Player_Count = 0

local function EndLess_Choose_over_Handler( )
    if(nil ~= endLess_timer_dialog) then
        DestroyTimerDialog(endLess_timer_dialog)
	    endLess_timer_dialog = nil
    end
    for i, v in pairs(EndLess_Lv_Dialg) do
        if(nil ~= EndLess_Lv_Dialg[i]) then
            DialogDisplay(Player(i - 1), EndLess_Lv_Dialg[i], false)
            DialogDestroy(EndLess_Lv_Dialg[i])
        end
    end
    cur_endless_lv = endless_choose_lv - 1
    local timer = CreateTimer()
    TimerStart(timer, 20, false, EndLessComing)
    DisplayTextToAll("|cffffcc00波数投票结束，无尽将从第" .. endless_choose_lv .. "波开始...|r", 6)

    if( 50 <= endless_choose_lv )then
        --添加无尽魔石和木头奖励
        local Count
        if(50 == endless_choose_lv)then
            Count = 3
        elseif(100 == endless_choose_lv)then
            Count = 7
        elseif(150 == endless_choose_lv)then
            Count = 11
        elseif(200 == endless_choose_lv)then
            Count = 15
        elseif(250 == endless_choose_lv)then
            Count = 19
        elseif(300 == endless_choose_lv)then
            Count = 23
        end
        local item
        local worker
        for i, v in pairs(Player_Index_Arr) do
            worker = Player_Build_Unit[v + 1]
            item = CreateItem(GetId('i329'), GetUnitX(worker), GetUnitY(worker))
            SetItemCharges(item, Count )
            UnitAddItem( worker, item)
            SetPlayerState(Player(v), PLAYER_STATE_RESOURCE_LUMBER, GetPlayerState(Player(v), PLAYER_STATE_RESOURCE_LUMBER) + Count * 100)
        end
        DisplayTextToAll("|cffffcc00跳波奖励发放：|r" .. "|c000EEE00" .. Count .. "个无尽魔石|r|cffffcc00、|r|c000EEE00" .. Count * 100 .. "个木材|r", 6)
    end
end

local function EndLess_Lv_Choose_1( )
    endless_choose_lv = 1
    endless_Choose_Count = endless_Choose_Count + 1
    if( endless_Choose_Player_Count <= endless_Choose_Count) then
        EndLess_Choose_over_Handler()
    end
end

local function EndLess_Lv_Choose_50( )
    if(50 < endless_choose_lv) then
        endless_choose_lv = 50
    end
    endless_Choose_Count = endless_Choose_Count + 1
    if( endless_Choose_Player_Count <= endless_Choose_Count) then
        EndLess_Choose_over_Handler()
    end
end

local function EndLess_Lv_Choose_100( )
    if(100 < endless_choose_lv) then
        endless_choose_lv = 100
    end
    endless_Choose_Count = endless_Choose_Count + 1
    if( endless_Choose_Player_Count <= endless_Choose_Count) then
        EndLess_Choose_over_Handler()
    end
end

local function EndLess_Lv_Choose_150( )
    if(150 < endless_choose_lv) then
        endless_choose_lv = 150
    end
    endless_Choose_Count = endless_Choose_Count + 1
    if( endless_Choose_Player_Count <= endless_Choose_Count) then
        EndLess_Choose_over_Handler()
    end
end

local function EndLess_Lv_Choose_200( )
    if(200 < endless_choose_lv) then
        endless_choose_lv = 200
    end
    endless_Choose_Count = endless_Choose_Count + 1
    if( endless_Choose_Player_Count <= endless_Choose_Count) then
        EndLess_Choose_over_Handler()
    end
end

local function EndLess_Lv_Choose_250( )
    if(250 < endless_choose_lv) then
        endless_choose_lv = 250
    end
    endless_Choose_Count = endless_Choose_Count + 1
    if( endless_Choose_Player_Count <= endless_Choose_Count) then
        EndLess_Choose_over_Handler()
    end
end

local function EndLess_Lv_Choose_300( )
    if(300 < endless_choose_lv) then
        endless_choose_lv = 300
    end
    endless_Choose_Count = endless_Choose_Count + 1
    if( endless_Choose_Player_Count <= endless_Choose_Count) then
        EndLess_Choose_over_Handler()
    end
end

local function ChooseEndLessOver( )
    DestroyTimer(GetExpiredTimer())
    if( endless_Choose_Player_Count > endless_Choose_Count) then
        --有人弃权的话不管
        -- endless_choose_lv = 1
        if endless_choose_lv > 300 then
            endless_choose_lv = 1
        end
        EndLess_Choose_over_Handler()
    end
    if(nil == endLess_timer_dialog) then
        return
    end
    DestroyTimerDialog(endLess_timer_dialog)
    endLess_timer_dialog = nil
end

local function EndLessChooseLv( )
    DestroyTimer(GetExpiredTimer())
    for i,v in pairs(Player_Index_Arr) do
        local dialog = DialogCreate()
        DialogSetMessage(dialog, "波数选择")
        DisplayTextToPlayer(Player(v), 0, 0, "|cffffcc00请选择波数...|r")
        local trig = CreateTrigger()
        TriggerRegisterDialogButtonEvent(trig, DialogAddButton(dialog, "从第1波开始", 85))
        TriggerAddAction(trig, EndLess_Lv_Choose_1)
        trig = CreateTrigger()
        TriggerRegisterDialogButtonEvent(trig, DialogAddButton(dialog, "从第50波开始（60波开始计算无尽层数）", 86))
        TriggerAddAction(trig, EndLess_Lv_Choose_50)
        trig = CreateTrigger()
        TriggerRegisterDialogButtonEvent(trig, DialogAddButton(dialog, "从第100波开始（110波开始计算无尽层数）", 87))
        TriggerAddAction(trig, EndLess_Lv_Choose_100)
        trig = CreateTrigger()
        TriggerRegisterDialogButtonEvent(trig, DialogAddButton(dialog, "从第150波开始（160波开始计算无尽层数）", 88))
        TriggerAddAction(trig, EndLess_Lv_Choose_150)
        trig = CreateTrigger()
        TriggerRegisterDialogButtonEvent(trig, DialogAddButton(dialog, "从第200波开始（210波开始计算无尽层数）", 89))
        TriggerAddAction(trig, EndLess_Lv_Choose_200)
        trig = CreateTrigger()
        TriggerRegisterDialogButtonEvent(trig, DialogAddButton(dialog, "从第250波开始（260波开始计算无尽层数）", 90))
        TriggerAddAction(trig, EndLess_Lv_Choose_250)
        trig = CreateTrigger()
        TriggerRegisterDialogButtonEvent(trig, DialogAddButton(dialog, "从第300波开始（300波开始计算无尽层数）", 90))
        TriggerAddAction(trig, EndLess_Lv_Choose_300)
        DialogDisplay(Player(v), dialog, true)
        EndLess_Lv_Dialg[v + 1] = dialog
        endless_Choose_Player_Count = endless_Choose_Player_Count + 1
	end
	local timer = CreateTimer()
	endLess_timer_dialog = CreateTimerDialog(timer)
	TimerDialogSetTitle(endLess_timer_dialog, "选择模式时间")
	TimerDialogDisplay(endLess_timer_dialog, true)
	TimerStart(timer, 15, false, ChooseEndLessOver)
end

local function ChooseEndLessWaitOver( )
    DestroyTimer(GetExpiredTimer())
    local timer = CreateTimer()
    TimerStart(timer, 15, false, EndLessChooseLv)
    DisplayTextToAll("|cffffcc00波数选择的规则如下：|r", 14)
    DisplayTextToAll("|cffffcc001、四个人分别选择一个波数，无尽会按照选择最低的层数开始。|r", 12)
    DisplayTextToAll("|cffffcc002、如果无尽不是从第1波开始，那么玩家需要坚持到（开始波数+10）波数才能开始计算无尽层数。比如：从50波开始，60波之前失败的玩家不计算无尽层数。|r", 12)
end

local function ChooseEndLess()
    Game_Mode = 1
    DisplayTextToAll("|cffffcc00即将选择波数...|r", 5)
    local timer = CreateTimer()
    TimerStart(timer, 6, false, ChooseEndLessWaitOver)
    if(2 == GAME_ENDLESS_TYPE) then
        AddSpecialEffectLoc("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportTo.mdl", GetRectCenter(gg_rct_run_rect_7))
        AddSpecialEffectLoc("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportTo.mdl", GetRectCenter(gg_rct_run_rect_10))
        AddSpecialEffectLoc("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportTo.mdl", GetRectCenter(gg_rct_run_rect_19))
        AddSpecialEffectLoc("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportTo.mdl", GetRectCenter(gg_rct_run_rect_16))
    end
end

local function ChooseAbyssHandler()
    Game_Mode = 2
    DestroyTimer(GetExpiredTimer())
    Abyss_Init()
    Damage_Panel_Destory()
end
local function ChooseEndLessHandler()
    DestroyTimer(GetExpiredTimer())
    ChooseEndLess()
end

function BOSS_Over_Hander( )
    DestroyTimer(BossStopTimer)
    DestroyTimerDialog(_BossDialog)
    _BossDialog = nil
    BossStopTimer = nil
    ClearAllMon()
    --开启无尽                                          吃鸡模式 没有无尽

    --熟练度增加和发放英雄熟练度
    DZAPI_Add_HeroExp_AllNum()
    DZAPI_AllHero_AddExp()

    if(0 < Kill_Boss_Num and 0 ~= GAME_MODE_CHOOSE and 3 ~= GAME_ENDLESS_TYPE) then
        DisplayTextToAll("|cffFFFFFF你们一共杀死了|r|cffffcc00" .. Kill_Boss_Num .."|r|cffFFFFFF个肉山|r", 5)
        DisplayTextToAll("|cffffcc00每个玩家奖励|r|cffEE7621" .. (Kill_Boss_Num * 8000) .."|r|cffffcc00金币|r", 5)
        SetPlayerState( Player(0), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(0), PLAYER_STATE_RESOURCE_GOLD) + (Kill_Boss_Num * 8000))
        SetPlayerState( Player(1), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(1), PLAYER_STATE_RESOURCE_GOLD) + (Kill_Boss_Num * 8000))
        SetPlayerState( Player(2), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(2), PLAYER_STATE_RESOURCE_GOLD) + (Kill_Boss_Num * 8000))
        SetPlayerState( Player(3), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(3), PLAYER_STATE_RESOURCE_GOLD) + (Kill_Boss_Num * 8000))
        local timer = CreateTimer()
        --深渊
        if(2 == GAME_MODE_CHOOSE) then
            DisplayTextToAll("|cffffcc00接下来你们将进入深渊模式！|r", 4)
            TimerStart(timer, 5, false, ChooseAbyssHandler)
        --无尽
        elseif(1 == GAME_MODE_CHOOSE) then
            DisplayTextToAll("|cffffcc00接下来你们将进入无尽模式！|r", 4)
            TimerStart(timer, 5, false, ChooseEndLessHandler)
            Multiboard_EndLess_Start()
        end
        for i, v in pairs(Player_Index_Arr) do
            UpdatePlayerDzapiData(v)
        end
    --胜利
    else
        VictoryOfEveryOne()
    end
end
function EndLessComing( )
    DestroyTimer(GetExpiredTimer())
    for i, v in pairs(Player_Build_Unit) do
        UnitRemoveAbility( v, GetId('J001') )
        UnitRemoveAbility( v, GetId('J006') )
        UnitRemoveAbility( v, GetId('J004') )
        UnitRemoveAbility( v, GetId('J005') )
        WAbility_Remove()
    end
    DisplayTextToAll("|cffffcc00恭喜你们开启了无尽关卡！无尽关卡即将来袭..|r", 10)
    if(2 == GAME_ENDLESS_TYPE) then
        DisplayTextToAll("|cffffcc00队友BUFF加成：当前玩家数量为" .. GetArrRealLen(Player_Index_Arr) .. "个，无尽怪物血量减少为原来的" .. 100 - GetArrRealLen(Player_Index_Arr) * 10 .. "%|r。", 10)
    end
    Damage_Panel_Reset()
    Damage_Panel_Start()
    MonsterShow_showDialog()
end

function CheckAbiltity(monster)
    if(0 < GetUnitAbilityLevel(monster, GetId('N512'))) then
        IssueImmediateOrder( monster, "manashieldon" )
        return
    end
end

function CreateDamageTrig( unit , locB_index)
    local trig = CreateTrigger()
	TriggerRegisterUnitEvent(trig, unit, EVENT_UNIT_DAMAGED)
   -- TriggerAddAction(trig, anyUnitDamaged)
    TriggerAddCondition(trig, Condition(anyUnitDamaged))

    local i = 1
    while(nil ~= mon_arr[i])
    do
        i = i + 1
    end
    local Player_logo = ""
    mon_arr[i] = unit
    mon_next_pos_index[i] = locB_index
    mon_damage_trig_arr[i] = trig
    --if(1 == GAME_ENDLESS_TYPE) then
        if(0 == locB_index) then
            AddArrAny(Mon_Mode1_0, unit)
            SetUnitColor( unit, PLAYER_COLOR_RED )
            Player_logo = "N740"
        elseif(1 == locB_index) then
            AddArrAny(Mon_Mode1_1, unit)
            SetUnitColor( unit, PLAYER_COLOR_BLUE )
            Player_logo = "N741"
        elseif(2 == locB_index) then
            AddArrAny(Mon_Mode1_2, unit)
            SetUnitColor( unit, PLAYER_COLOR_CYAN )
            Player_logo = "N742"
        elseif(3 == locB_index) then
            AddArrAny(Mon_Mode1_3, unit)
            SetUnitColor( unit, PLAYER_COLOR_PURPLE )
            Player_logo = "N743"
        end
        if nil ~= Player_logo and "" ~= Player_logo then
            UnitAddAbility( unit, GetId(Player_logo) )
        end
    --end
	trig = nil
end

function next_monster_time(  )
    --没有波数了结束
    next_monLv = cur_monLv + 1
    --无尽
    if(1 == Game_Mode) then
        if(0 >= GetArrRealLen(Player_Index_Arr)) then
            DisplayTextToAll("检测到没有一个在线玩家，游戏结束....")
            return
        end
        delayTimeRunFunc(MonsterShow_showDialog, endlessDelay)
        return
    end
    if(next_monLv > #time_of_show)
    then
        --这里是53波结束  54波出来的地方
        if 5 == GAME_ENDLESS_TYPE then
            Double_Modle_LessMon()
        else
            delayTimeRunFunc(MoneyShow_showDialog, time_of_show[cur_monLv])
        end
        return
    end
    --如果是BOSS关，就插入金币奖励关
    if(0 == cur_monLv - math.floor(cur_monLv/5) * 5 and next_monLv <  #time_of_show ) then
        delayTimeRunFunc(MoneyShow_showDialog, time_of_show[cur_monLv])
    end
    delayTimeRunFunc(MonsterShow_showDialog, time_of_delay_show[next_monLv])
end

function delayToStopMon(  )
    local timeCount = time_of_show[cur_monLv]
    if(1 == Game_Mode) then
        if(IsEndLessBos()) then
            timeCount = endlessBossShow
        else
            timeCount = endlessShow
        end
    end
    delayTimeRunFunc(StopMon, timeCount)
end

function StopMon( )
    if(nil ~= _mon_rate_trig)
    then
        DisableTrigger(_mon_rate_trig)
        DestroyTrigger(_mon_rate_trig)
    end
    cur_whether_special_Mon = false
end


function Trig_Scend_Any_Event()
    local trig = CreateTrigger()
    --TriggerRegisterTimerEvent(trig, 1.0, true)
    
    --TriggerAddAction(trig, ScendEveryAnyEvent)
    TriggerRegisterPlayerUnitEventSimple( trig, Player(11), EVENT_PLAYER_UNIT_ISSUED_ORDER )
    TriggerAddAction(trig, HelpMonKeepMove)
    trig = CreateTrigger()
    TriggerRegisterPlayerUnitEvent(trig, Player(11), EVENT_PLAYER_UNIT_SPELL_FINISH, nil)
    TriggerAddAction(trig, SkillOverMonKeepMove)
    trig = CreateTrigger()
    TriggerRegisterPlayerUnitEvent(trig, Player(11), EVENT_PLAYER_UNIT_SPELL_ENDCAST, nil)
    TriggerAddAction(trig, SkillOverMonKeepMove)
    trig = nil
end
--防止卡兵
function HelpMonKeepMove()
    if(OrderId2String(GetIssuedOrderId()) ~= "stop") then
        return
    end
    MonKeepMove(GetTriggerUnit())
end

function SkillOverMonKeepMove( )
    MonKeepMove(GetTriggerUnit())
end

--清空所有怪物
function ClearAllMon()
    for i,v in pairs(mon_arr) do
		if v ~= nil then
			RemoveUnit(v)
		end
    end
    mon_arr = {}
    Mon_Mode1_0 = {}
    Mon_Mode1_1 = {}
    Mon_Mode1_2 = {}
    Mon_Mode1_3 = {}
end

function MonKeepMove(unit)
    local i = tostring(GetUnitUserData(unit))
	i = tonumber(Split(i, "50")[2])
    if(nil == i or -1 == i or nil == pos_arr_monster_path[i])
    then
        return
    end
    local loc = GetRectCenter(pos_arr_monster_path[i])
    IssuePointOrderLoc(unit, "move", loc)
    RemoveLocation(loc)
end

function RemovePlayerAllUnit( player )
    local worker = Player_Build_Unit[GetPlayerId(player) + 1]
    --孤狼销毁物品
    local itemList = ItemLock_ALL[GetPlayerId(player) + 1]
    if(0 < GetUnitAbilityLevel(worker, GetId('B160'))) then
        SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, 0 )
        for i, v in pairs(itemList) do
            if(nil ~= v) then
                RemoveItem(v)
            end
        end
    end
    for i, v in pairs(itemList) do
        if GetItemTypeId(v) == GetId('i284') or GetItemTypeId(v) == GetId('i285') then
            RemoveItem(v)
            itemList[i] = nil
        end
    end
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 10000, null)
    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, player)) then 
            if(false == IsWorker(unit)) then 
                RemoveUnit(unit) 
            end
        end
        if (nil == unit) then break end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

function UpdatePlayerDzapiData(playerID, isLast)
    isLast = isLast or false
    local index = IsInTable(playerID, Player_Index_Arr)
    if(-1 == index) then
		return
    end

    local flag = 1

    --活动期间增加100%积分
    --flag = flag + 1
    --回流玩家增加50%积分
    local IsHuiLiuArr = Jglobals.Is_HuiLiu_Player
    if IsHuiLiuArr[playerID] then
        flag = flag + 0.5
    end

    if DZAPI_Have_TouXiang(Player(playerID)) then
        flag = flag + 0.5
    end 
    
    -- SHOPITEM03 改成 SHOPITEM69
    if(CheckPlayerHasShopItem(playerID, "SHOPITEM69"))then
        flag = flag + 1
    end
    if(CheckPlayerHasShopItem(playerID, "SHOPITEM08") and CheckPlayerHasZanZhu(playerID))then
        flag = flag + 0.5
    end
    if(4 <= GAME_LEVEL) then
        if 6 == GAME_LEVEL then
            flag = flag + 0.5
        else
            flag = flag + 0.4
        end
    end
    --带新手积分有加成30%
    if(-1 ~= IsInTable(playerID, Player_Extra_Score_Arr) and true == Extra_Score_Flag ) then
        flag = flag + 0.3
    end
    --公会福利
    if (-1 ~= IsInTable(playerID, IS_GUIDE_PLAYER))then
        flag = flag + 0.2
    end
    --信誉分少于100积分减半
    if(0 > DZAPI_CSCORE_SET4(playerID))then
        flag = flag - 0.5
    end

    --刀圈春季本 数据更新
    if(CheckPlayerHasShopItem(playerID, "SHOPITEM24")) then
        DZAPI_Update_DotaTDSprStr(playerID)
    end

    --刀圈夏季本 数据更新
    if(CheckPlayerHasShopItem(playerID, "SHOPITEM39")) then
        DZAPI_Update_DotaTDSumStr(playerID)
    end

    --刀圈秋季本 数据更新
    DZAPI_Update_DotaTDAutStr(playerID)
--[[     if(CheckPlayerHasShopItem(playerID, "SHOPITEM48")) then
        DZAPI_Update_DotaTDAutStr(playerID)
    end ]]
    
    --刀圈冬季本 数据更新
    DZAPI_Update_DotaTDWinStr(playerID)
--[[     if(CheckPlayerHasShopItem(playerID, "SHOPITEM60")) then
        DZAPI_Update_DotaTDAutStr(playerID)
    end ]]

    --春季战令 数据更新
    DZAPI_Update_DotaTDWarStr(playerID)
    --夏季战令 数据更新
    DZAPI_Update_DotaTDWarStr_Sum(playerID)
--[[     if(CheckPlayerHasShopItem(playerID, "SHOPITEM70")) then
        DZAPI_Update_DotaTDAutStr(playerID)
    end ]]
    --RN大乱斗不加入无尽排名
    local double_num = 0
    if(4 ~= GAME_ENDLESS_TYPE)then
        --DisplayTextToForce(GetPlayersAll(), "加入")
        if(5 == GAME_ENDLESS_TYPE) then
            double_num = cur_monLv + Double_cur_num - 1
            if 54 <= cur_monLv then
                double_num = cur_monLv + Double_cur_num
            end
        end
        if(0 == playerID) then
            if 0 < cur_endless_lv then
    --[[             if(1 == GAME_ENDLESS_TYPE) then
                    Jglobals.endless_one_New0 = cur_endless_lv + J100_TouZhiDian_Arr[1]
                else
                    Jglobals.endless_team_New0 = cur_endless_lv + J100_Get_Team_TouZhiDian() 
                end ]]
                if(1 == GAME_ENDLESS_TYPE) then
                    Jglobals.endless_one_New0 = cur_endless_lv
                else
                    Jglobals.endless_team_New0 = cur_endless_lv
                end
            end
            if(5 == GAME_ENDLESS_TYPE) then
                Jglobals.Double_endless_one_New0 = double_num
            end
            Jglobals.scoreNew0 = math.floor(Multiboard_Players_Value[index] / 100 * flag)
            Jglobals.MidAutumnNewScore0 = math.floor(Multiboard_Players_Value[index] / 50 * flag)
            SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 11 )
        elseif(1 == playerID) then
            if 0 < cur_endless_lv then
    --[[             if(1 == GAME_ENDLESS_TYPE) then
                    Jglobals.endless_one_New1 = cur_endless_lv + J100_TouZhiDian_Arr[2]
                else
                    Jglobals.endless_team_New1 = cur_endless_lv + J100_Get_Team_TouZhiDian()
                end ]]
                if(1 == GAME_ENDLESS_TYPE) then
                    Jglobals.endless_one_New1 = cur_endless_lv
                else
                    Jglobals.endless_team_New1 = cur_endless_lv
                end
            end
            if(5 == GAME_ENDLESS_TYPE) then
                Jglobals.Double_endless_one_New1 = double_num
            end
            Jglobals.scoreNew1 = math.floor(Multiboard_Players_Value[index] / 100 * flag)
            Jglobals.MidAutumnNewScore1 = math.floor(Multiboard_Players_Value[index] / 50 * flag)
            SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 12 )
        elseif(2 == playerID) then
            if 0 < cur_endless_lv then
    --[[             if(1 == GAME_ENDLESS_TYPE) then
                    Jglobals.endless_one_New2 = cur_endless_lv + J100_TouZhiDian_Arr[3]
                else
                    Jglobals.endless_team_New2 = cur_endless_lv + J100_Get_Team_TouZhiDian()
                end ]]
                if(1 == GAME_ENDLESS_TYPE) then
                    Jglobals.endless_one_New2 = cur_endless_lv
                else
                    Jglobals.endless_team_New2 = cur_endless_lv
                end
            end
            if(5 == GAME_ENDLESS_TYPE) then
                Jglobals.Double_endless_one_New2 = double_num
            end
            Jglobals.scoreNew2 = math.floor(Multiboard_Players_Value[index] / 100 * flag)
            Jglobals.MidAutumnNewScore2 = math.floor(Multiboard_Players_Value[index] / 50 * flag)
            SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 13 )
        elseif(3 == playerID) then
            if 0 < cur_endless_lv then
    --[[            if(1 == GAME_ENDLESS_TYPE) then
                    Jglobals.endless_one_New3 = cur_endless_lv + J100_TouZhiDian_Arr[4]
                else
                    Jglobals.endless_team_New3 = cur_endless_lv + J100_Get_Team_TouZhiDian()
                end ]]
                if(1 == GAME_ENDLESS_TYPE) then
                    Jglobals.endless_one_New3 = cur_endless_lv
                else
                    Jglobals.endless_team_New3 = cur_endless_lv
                end
            end
            if(5 == GAME_ENDLESS_TYPE) then
                Jglobals.Double_endless_one_New3 = double_num
            end
            Jglobals.scoreNew3 = math.floor(Multiboard_Players_Value[index] / 100 * flag)
            Jglobals.MidAutumnNewScore3 = math.floor(Multiboard_Players_Value[index] / 50 * flag)
            SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 14 )
        end
    end
end


function OnePlayerFailed(player)
    for i = 0, 3, 1 do
        if(Player(i) == player) then
            local flag = false
            if(1 == GetArrRealLen(Player_Index_Arr) and 1 == Game_Mode) then
                flag = true
            end
            if(1 == Game_Mode) then
                if(1 ~= endless_choose_lv) then
                    if(endless_choose_lv + 10 <= cur_endless_lv) then
                        UpdatePlayerDzapiData(i, flag)
                        DisplayTextToPlayer(player, 0, 0, "|cffffcc00您的怪物数量超出限制，已经变为观看模式，您坚持到了第" .. cur_endless_lv.. "波。|r")
                        if(cur_endless_lv > limit_monLv * 0.98 ) then
                            DisplayTextToPlayer(player, 0, 0, "|cff66CD00您的波数可能已经登上了个人无尽荣誉榜，为了方便网易官方作弊检测和刀圈官方审核，请保存nwg格式的录像，并注意通过官方人员好友申请，蟹蟹。|r")
                            DisplayTextToPlayer(player, 0, 0, "|cff66CD00请保存nwg格式的录像，否则有可能被检测为无效！|r")
                            DisplayTextToPlayer(player, 0, 0, "|cff66CD00请保存nwg格式的录像，否则有可能被检测为无效！|r")
                        end
                    else
                        DisplayTextToPlayer(player, 0, 0, "|cffffcc00您的怪物数量超出限制，已经变为观看模式，因为你们选择的是" .. endless_choose_lv .. "波，您没有到达" .. (endless_choose_lv + 10) .. "波，所以不计算无尽层数。|r")
                    end
                else
                    UpdatePlayerDzapiData(i, flag)
                    DisplayTextToPlayer(player, 0, 0, "|cffffcc00您的怪物数量超出限制，已经变为观看模式，您坚持到了第" .. cur_endless_lv .. "波。|r")
                    if( cur_endless_lv > limit_monLv * 0.98 ) then
                        DisplayTextToPlayer(player, 0, 0, "|cff66CD00您的波数可能已经登上了个人无尽荣誉榜，为了方便网易官方作弊检测和刀圈官方审核，请保存nwg格式的录像，并注意通过官方人员好友申请，蟹蟹。|r")
                        DisplayTextToPlayer(player, 0, 0, "|cff66CD00请保存nwg格式的录像，否则有可能被检测为无效！|r")
                        DisplayTextToPlayer(player, 0, 0, "|cff66CD00请保存nwg格式的录像，否则有可能被检测为无效！|r")
                    end
                end
            else
                UpdatePlayerDzapiData(i, flag)
                DisplayTextToPlayer(player, 0, 0, "|cffffcc00您的怪物数量超出限制，已经变为观看模式。|r")
            end
            Player_Index_Arr[IsInTable(i, Player_Index_Arr)] = nil
            if 5 == GAME_ENDLESS_TYPE then
                for b, tab in pairs(Player_Index_Arr_Double) do
                    for n, m in pairs(tab) do
                        if i == m then
                            Player_Index_Arr_Double[b][n] = nil
                        end
                    end
                end
            end
        else
            DisplayTextToPlayer(Player(i), 0, 0, "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00已经到极限了，变为观看模式|r。")
        end
    end

    if(0 >= GetArrRealLen(Player_Index_Arr)) then
        if(1 == Game_Mode) then
            VictoryOfEveryOne()
        else
            DefeatOfEveryOne()
        end
        return
    end
    --吃鸡模式
    if 3 == GAME_ENDLESS_TYPE then
		ShengCun_Rank_Change(player,1)
	end
    SetPlayerState( player, PLAYER_STATE_FOOD_CAP_CEILING,   0 )
    SetPlayerState( player, PLAYER_STATE_RESOURCE_FOOD_CAP, 0 )
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, player)) then 
            DropAllItemUnit(unit)
            if(IsWorker(unit)) then
                local itemList = ItemLock_ALL[GetPlayerId(player) + 1]
                if(0 < GetUnitAbilityLevel(unit, GetId('B160'))) then
                    SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, 0 )
                    for i, v in pairs(itemList) do
                        if(nil ~= v) then
                            RemoveItem(v)
                        end
                    end
                end
                
                for i, v in pairs(itemList) do
                    if GetItemTypeId(v) == GetId('i284') or GetItemTypeId(v) == GetId('i285') then
                        RemoveItem(v)
                        itemList[i] = nil
                    end
                end
                
                UnitRemoveAbility( unit, GetId('AInv') )
                UnitRemoveAbility( unit, GetId('S001') )
                UnitRemoveAbility( unit, GetId('J001') )
                UnitRemoveAbility( unit, GetId('J004') )
                UnitRemoveAbility( unit, GetId('J005') )
                UnitRemoveAbility( unit, GetId('J006') )
                UnitRemoveAbility( unit, GetId('W012') )
                UnitRemoveAbility( unit, GetId('W013') )
                UnitRemoveAbility( unit, GetId('W014') )
                UnitRemoveAbility( unit, GetId('W015') )
                UnitRemoveAbility( unit, GetId('W016') )
                UnitRemoveAbility( unit, GetId('W017') )
                UnitRemoveAbility( unit, GetId('W018') )
                UnitRemoveAbility( unit, GetId('W019') )
                UnitRemoveAbility( unit, GetId('W020') )
                UnitRemoveAbility( unit, GetId('W021') )
                UnitAddAbility( unit, GetId('J008') )
                UnitAddAbility( unit, GetId('J009') )
                UnitRemoveAbility( unit, GetId('T062') )
                UnitAddAbility( unit, GetId('T062') )
            else
                RemoveUnit(unit)
            end
        end
        if (nil == unit) then break end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    local player_mon_arr
    if(Player(0) == player) then
        player_mon_arr = Mon_Mode1_0
    elseif(Player(1) == player) then
        player_mon_arr = Mon_Mode1_1
    elseif(Player(2) == player) then
        player_mon_arr = Mon_Mode1_2
    elseif(Player(3) == player) then
        player_mon_arr = Mon_Mode1_3
    end
    Multiboard_End_Player(player)
    local index
    for i,v in pairs(player_mon_arr) do
        if v ~= nil then
            index = IsInTable(v, mon_arr)
            if(-1 ~= index) then
                mon_arr[index] = nil
            end
			RemoveUnit(v)
		end
	end
end

function DefeatOfEveryOne( )
    for i, v in pairs(Player_Index_Arr) do
        if(2 == GAME_ENDLESS_TYPE and DIAPI_CSCORE_ALREADY) then
            if(DIAPI_CSCORE_FLAG) then
                DZAPI_CSCORE_SET2(v)
            else
                DZAPI_CSCORE_SET3(v)
            end
        end
        UpdatePlayerDzapiData(v)
    end
    local timer = CreateTimer()
    TimerStart(timer, 5, false, DefeatHandler)
    local content = "|cffEE0000很遗憾！圈内怪物已经超出上限，游戏5秒后结束...|r"
    --深渊
    if(2 == Game_Mode) then
        if(1 < Abyss_Cur_Rank_Lv) then
            content = "|cff3CB371游戏结束，你们通关的深渊层数为：" .. (Abyss_Cur_Rank_Lv - 1) .. "|r"
        else
            content = "|cffEE0000很遗憾！没能在规定时间内击杀BOSS，游戏5秒后结束...|r"
        end
    end
    DisplayTextToAll( content , 6 )
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, unit)
        if(false == IsUnitOwnedByPlayer(unit, Player(11))) then 
            RemoveUnit(unit) 
        end
        if (nil == unit) then break end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    Game_Flag = 2
end

function DefeatHandler( )
    local dialog = DialogCreate()
    DialogSetMessage(dialog, "很遗憾，再努力努力吧！")

    local trig = CreateTrigger()
    TriggerRegisterDialogButtonEvent(trig, DialogAddButton(dialog, "退出", 81))
    TriggerAddAction(trig, QuitGame)

    for i = 0, 3, 1 do
        DialogDisplay(Player(i), dialog, true)
    end
end


function Save_JXLevel(playerID)
    local num = JiXian_LEVEL * 10
    local text = "|cffffcc00恭喜玩家"..GetPlayerNameStr(Player(playerID)).."通关极限"..JiXian_LEVEL.."！在极限模式中英雄伤害增加10%|r（指令-jx查看极限层数）"
    Jglobals.Use_Player = Player(playerID)
    Jglobals.TemporaryNum = JiXian_LEVEL
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 20 )
    DisplayTextToAll("|cffffcc00============================================|r", 10)
    DisplayTextToAll(text, 10)
    DisplayTextToAll("|cffffcc00============================================|r", 10)
end

function Save_JXBoss(playerID)
    local text = "|cffffcc00恭喜玩家"..GetPlayerNameStr(Player(playerID)).."击杀极限存档Boss！在极限模式中英雄伤害增加：0.2%|r（指令-jx查看击杀次数）"
    Jglobals.Use_Player = Player(playerID)
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 19 )
    DisplayTextToAll(text, 10)

end


function VictoryOfEveryOne( )
    local timer = CreateTimer()
    TimerStart(timer, 10, false, VictoryHandler)
    local text = " "
    local hasEndLess = true
    if 5 == GAME_ENDLESS_TYPE then
        text = "|cff3CB371恭喜通关双人闯关模式！|r"
    elseif(0 == Kill_Boss_Num or 3 > GAME_LEVEL) then
        text = "|cff3CB371恭喜通关！（困难以上模式下打死任意一只肉山即可开启无尽模式）|r"
    elseif(1 == Game_Mode) then
        if(1 ~= endless_choose_lv) then
            if(endless_choose_lv + 10 <= cur_endless_lv) then
                if(GAME_ENDLESS_TYPE == 2) then
                    text = "|cff3CB371恭喜你们坚持到了无尽" .. cur_endless_lv .. "波。|r"
                end
            else
                text = "|cff3CB371因为你们选择的是" .. endless_choose_lv .. "波，没有到达" .. (endless_choose_lv + 10) .. "波，所以不计算无尽层数。|r"
                hasEndLess = false
            end
        else
            if(GAME_ENDLESS_TYPE == 2) then
                text = "|cff3CB371恭喜你们坚持到了无尽" .. cur_endless_lv.. "波。|r"
            end
        end
    elseif(2 == Game_Mode) then
        text = "|cff3CB371恭喜通关目前所有深渊BOSS（未完待续）|r"
    end
    DisplayTextToAll(text, 10)
    ClearAllMon()
    Game_Flag = 1
    if(2 == GAME_ENDLESS_TYPE and DIAPI_CSCORE_ALREADY) then
        for i, v in pairs(Player_Index_Arr) do
            if(DIAPI_CSCORE_FLAG) then
                DZAPI_CSCORE_SET2(v)
            else
                DZAPI_CSCORE_SET3(v)
            end
        end
    end
    if(hasEndLess) then
        for i, v in pairs(Player_Index_Arr) do
            UpdatePlayerDzapiData(v)
        end
    end
end

function VictoryHandler( )
    local dialog = DialogCreate()
    DialogSetMessage(dialog, "胜利！")

    local trig = CreateTrigger()
    TriggerRegisterDialogButtonEvent(trig, DialogAddButton(dialog, "确定", 81))
    TriggerAddAction(trig, QuitGame)

    for i = 0, 3, 1 do
        DialogDisplay(Player(i), dialog, true)
    end
end

function QuitGame()
    EndGame(true)
end