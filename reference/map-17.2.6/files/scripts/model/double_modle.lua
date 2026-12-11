local LocArr = {
    --1
    Location(-1206.9, 1241.1),
    --1.1
    Location(-906.9, 1241.1),
    Location(1209.5, -1232.9),
    Location(909.5, -1232.9)
}
Double_GameOver = false

local function Move_Box(Box, Worker, skillTarLoc, Player)
    if nil ~= Box and nil ~= Worker and nil ~= skillTarLoc and nil ~= Player then
        SetUnitPositionLoc(Box, skillTarLoc)
        SetUnitPositionLoc(Worker, skillTarLoc)
        CreateEffByUnit("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportCaster.mdl", Box, "origin", 1.0)
        CreateEffByUnit("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportCaster.mdl", Worker, "origin", 1.0)
        if GetLocalPlayer() == Player then
            PanCameraToTimed(GetLocationX(skillTarLoc), GetLocationY(skillTarLoc), 0)
        end
    end

end

local function MovePlayerAndBox()
    local Worker
    local Box
    local num = 1
    for i,tab in pairs(Player_Index_Arr_Double) do
        for n,PlayerID in pairs(tab) do
           -- if 2 == n then
            Box = Player_Build_Box[PlayerID + 1]
            Worker = Player_Build_Unit[PlayerID + 1]
            delayTimeRunFunc(Move_Box,0.1,{Box, Worker, LocArr[num], Player(PlayerID)})
            num = num + 1
            --end
        end

    end

end
    
   
--双人闯关模式
function Double_Modle_Choose()
    --5是双人闯关模式
    GAME_ENDLESS_TYPE = 5
    -- 血量翻倍
    Double_Modle_Life_Num = 5
--[[     --透支减伤++
    J100_Damage_Phy = 4.6
    J100_Damage_Magic = 3.8
    J100_Damage_Other = 4.2
    -- ]]
    for i,v in pairs(Player_Index_Arr) do
        if 2 > GetArrRealLen(Player_Index_Arr_Double[1]) then
            AddArrAny(Player_Index_Arr_Double[1], v)
        else
            AddArrAny(Player_Index_Arr_Double[2], v)
        end
    end
    DisplayTextToAll("|cffffcc00主机选择了|r|cffEE7621双人闯关模式|r|cffffcc00玩家将两两组队，共同迎接挑战，击退56波敌人游戏获胜！！！|r", 8)
    DisplayTextToAll("1、|cffffcc00 每队玩家共享怪物空间，共享透支层数，共享妖刀成长值。（此模式下屏蔽挑战商店）", 8)
    DisplayTextToAll("2、|cffffcc00 小怪之间有可能出现变异头目，击杀之后会有<宝箱使者>发放奖励。", 8)
    DisplayTextToAll("3、|cffffcc00 怪物经验值会平均，经济归属于击杀者，合理利用资源闯过下一关。", 8)
    DisplayTextToAll("4、|cffffcc00 怪物的血量等属性较其他模式有所增强。", 8)
    DisplayTextToAll("3、|cffffcc00 每击败5波怪物，当前透支点+2，朝着终极噩梦前进吧！|r", 8)

	ChooseLvHandler()
    MovePlayerAndBox()
end


local Double_mon_Path = {4, 6, 23, 21}
Double_mon_Arr = {}
local Double_mon_damage_trig_arr = {}

function Double_DeadToRemoveUnitAndTrig(unit)
    local index = IsInTable(unit, Double_mon_Arr)
    Double_mon_Arr[index] = nil
--[[     DestroyTrigger(Double_mon_damage_trig_arr[index])
    Double_mon_damage_trig_arr[index] = nil ]]
end


--[[ local function Double_CreateDamageTrig( unit )
    local trig = CreateTrigger()
    TriggerRegisterUnitEvent(trig, unit, EVENT_UNIT_DAMAGED)
    TriggerAddAction(trig, anyUnitDamaged)

    local i = 1
    while(nil ~= Double_mon_Arr[i])
    do
        i = i + 1
    end
    Double_mon_Arr[i] = unit
    Double_mon_damage_trig_arr[i] = trig
    trig = nil
end
 ]]

--在外圈刷新的福利boss
function Double_Modle_Outside_Boss()
    if 5 ~= GAME_ENDLESS_TYPE then 
        return
    end
    DisplayTextToAll("|cff5CACEE警告！外圈出现不明boss！|r", 10)
    local randomIndex
    local locA
    local monster
    local locB
    local MaxHP = 3000 * cur_monLv
    local defnum = 10 * cur_monLv

    for i,tab in pairs(Player_Index_Arr_Double) do
        for n,m in pairs(tab) do
            randomIndex = GetRandomInt(1, 4)
            locA = GetRectCenter(pos_arr_monster_path[Double_mon_Path[randomIndex]])
            PingMinimap( GetLocationX(locA), GetLocationY(locA), 2 )
            monster = CreateUnitAtLoc(Player(11), GetId('m402'), locA, 0)
            UnitSetUsesAltIcon(monster, true)
            RemoveGuardPosition(monster)
            SetUnitUserData(monster, tonumber(Double_mon_Path[randomIndex] .. "50" .. randomIndex))
        
            --血量
            SetUnitState( monster, UNIT_STATE_MAX_LIFE, MaxHP )
            SetUnitState( monster, UNIT_STATE_LIFE,  MaxHP)
            --护甲
            SetUnitState( monster, ConvertUnitState(0x20), defnum)

            --Double_CreateDamageTrig(monster)
            if 1 == i then
                --AddArrAny(Mon_Mode1_0, monster)
                CreateDamageTrig( monster , 0)
                UnitAddAbility( monster, GetId("N701") )
            else
               -- AddArrAny(Mon_Mode1_2, monster)
               CreateDamageTrig( monster , 2)
                UnitAddAbility( monster, GetId("N703") )
            end
            AddArrAny(Double_mon_Arr, monster)
            randomIndex = randomIndex + 1
            if(4 < randomIndex) then
                randomIndex = randomIndex - 4
            end
            locB = GetRectCenter(pos_arr_monster_path[Double_mon_Path[randomIndex]])
            IssuePointOrderLoc(monster, "move", locB)
            break
        end
    end

end


function Dobule_Monster_Run(unit)
    local i = 0
    local trig_region
    for _ in _loop_() do
		if nil == pos_arr_monster_path_region[i] then break end
		trig_region = pos_arr_monster_path_region[i]
		if GetTriggeringRegion() == trig_region then
			if true then break end
		end
		i = i + 1
    end
    local index = IsInTable(i, Double_mon_Path)
    if(-1 == index) then
        return
    end
    index = index + 1
    if(4 < index) then
        index = index - 4
    end
    
    --DisplayTextToAll(index .. "||" .. i, 10)
    SetUnitUserData(unit, tonumber(i .. "50" .. Double_mon_Path[index]))
    IssuePointOrderLoc(unit, "move", GetRectCenter(pos_arr_monster_path[Double_mon_Path[index]]))
end


--------------------------------------------------------------------
Double_Flag_GameOver = false
--出兵倒计时
local time_count_down = 32
--每波兵持续时间
local time_loop = 40
--频率
local time_updata = 1
local Model_Flag_Arr = {0, 0}

Double_cur_num = 1
local next_num = 1

local Double_timerDialog 
local _Double_Mon_trig
local _Double_GaneOver_trig

local Mon_ID_Arr = {
    GetId("m405"),
    GetId("m406"),
--[[     GetId("m407"),
    GetId("m408") ]]
}

function Double_StopMon( )
    if(nil ~= _Double_Mon_trig)
    then
        DisableTrigger(_Double_Mon_trig)
        DestroyTrigger(_Double_Mon_trig)
    end
    if Double_cur_num >= #Mon_ID_Arr then
        --开始遍历怪物组了
        Double_Flag_GameOver = true
    end
    
end

function Double_StopMon_Time()
    delayTimeRunFunc(Double_StopMon, time_loop)
end

local function judge_WinOrDef()
    DestroyTimer(GetExpiredTimer())
    DestroyTimerDialog(_Double_GaneOver_trig)
    _Double_GaneOver_trig = nil
    if Double_GameOver then 
        return
    end
    DisplayTextToAll("未能击败圈内所有怪物，游戏结束", 6)
    DefeatOfEveryOne()
end
--3分钟清完场上怪物
local function Game_Over_Time()
    local monTimer=CreateTimer()

    TimerStart(monTimer, 180, false, judge_WinOrDef)
    
    if(nil ~= _Double_GaneOver_trig)
    then
        DestroyTimerDialog(_Double_GaneOver_trig)
        _Double_GaneOver_trig = nil
    end
    _Double_GaneOver_trig = CreateTimerDialog(monTimer)
    TimerDialogSetTitle(_Double_GaneOver_trig, "游戏结束倒计时")
    TimerDialogDisplay(_Double_GaneOver_trig, true)
    
end

local function Double_next_monster_time()
    next_num = Double_cur_num + 1
    if next_num > #Mon_ID_Arr then
        delayTimeRunFunc(Game_Over_Time, 40) 
        return
    end
    delayTimeRunFunc(LessMonShow_showDialog, 18)  
end

local function Double_Modle_Create_Mon(locA, locB_index, index)
    local locB = GetRectCenter(pos_arr_monster_path[locB_index])
    local monName = Mon_ID_Arr[Double_cur_num]
    local monster = CreateUnitAtLoc(Player(11), monName, locA, bj_UNIT_FACING)
    SetUnitUserData(monster, tonumber("10050" .. locB_index))
    SetUnitState( monster, UNIT_STATE_MANA, GetUnitState(monster, UNIT_STATE_MAX_MANA) )
    local lvFlg = GetGameLvFlag()
    SetUnitState( monster, UNIT_STATE_MAX_MANA, GetUnitState(monster, UNIT_STATE_MAX_MANA) * lvFlg)
    SetUnitState( monster, UNIT_STATE_MANA,     GetUnitState(monster, UNIT_STATE_MAX_MANA))
    local Damage_Reduce_Lv = J100_Get_Monster_Damage_Reduce(locB_index + 1)
    local touZhi_Num = J100_Get_Monster_Addition(locB_index + 1)

    if(Damage_Reduce_Lv > 0) then
        UnitAddAbility(monster,GetId("T202"))
        UnitMakeAbilityPermanent( monster, true, GetId("T202"))
        SetUnitAbilityLevel(monster, GetId("T202"),Damage_Reduce_Lv)
        SetUnitState( monster, ConvertUnitState(0x20), GetUnitState(monster, ConvertUnitState(0x20)) * (1 + J100_Get_Monster_HuJia_Add(locB_index + 1)))
    end
    local variation = 1
    if 0 == Model_Flag_Arr[index] and 15 >= GetRandomInt(1, 100) then
        variation = 3
        local scaleFlag = Get_UnitData_By_ID(monName, "modelScale") * 1.5
        SetUnitScale(monster,scaleFlag,scaleFlag,scaleFlag )
        Model_Flag_Arr[index] = 1
    end
    SetUnitState( monster, UNIT_STATE_MAX_LIFE, GetUnitState(monster, UNIT_STATE_MAX_LIFE) * lvFlg * touZhi_Num * variation )
    SetUnitState( monster, UNIT_STATE_LIFE,     GetUnitState(monster, UNIT_STATE_MAX_LIFE))

    CheckAbiltity(monster)
	RemoveGuardPosition(monster)
    IssuePointOrderLoc(monster, "move", locB)
    CreateDamageTrig(monster, locB_index)
    RemoveLocation(locB)

	monster = nil
    
end

local function Trig_monsterShow_Double()
    for i,tab in pairs(Player_Index_Arr_Double) do
        for n,playerid in pairs(tab) do
            if 1 == i then
                Double_Modle_Create_Mon(pos_arr_monster_start[0], 0, 1)
            else
                Double_Modle_Create_Mon(pos_arr_monster_start[2], 2, 2)   
            end
            break
        end
    end
end

local function Double_monsterShow()
    _Double_Mon_trig = CreateTrigger()
    Model_Flag_Arr = {0, 0}
	TriggerRegisterTimerEventPeriodic(_Double_Mon_trig, time_updata)
    TriggerAddAction(_Double_Mon_trig, Trig_monsterShow_Double)

end

local function count_down_Over()
    DestroyTimer(GetExpiredTimer())
    DestroyTimerDialog(Double_timerDialog)
    Double_timerDialog = nil

    local failArr = Multiboard_CheckNum_Double_Modle()

    for i, v in pairs(failArr) do
        OnePlayerFailed(Player(v))
    end

    Double_cur_num = next_num

    Double_StopMon_Time()
    Double_next_monster_time()
    --怪物出现
    Double_monsterShow()

end

function LessMonShow_showDialog()
    local monTimer=CreateTimer()

    TimerStart(monTimer, time_count_down, false, count_down_Over)

    if(nil ~= Double_timerDialog)
    then
        DestroyTimerDialog(Double_timerDialog)
        Double_timerDialog = nil
    end
    Double_timerDialog = CreateTimerDialog(monTimer)
    local descStr = ""
    local contentStr = ""
        descStr = "最终试炼"
    
        contentStr = descStr.."第".. next_num .."波" 
        if next_num >= #Mon_ID_Arr then
            contentStr = "最后一波！！！"
        end
  
    TimerDialogSetTitle(Double_timerDialog, contentStr)
    TimerDialogDisplay(Double_timerDialog, true)
end


function Double_Modle_LessMon()
    delayTimeRunFunc(LessMonShow_showDialog, 18)
end

function Double_Game_Over(killUnit)
    local playerID = GetPlayerId(GetOwningPlayer(killUnit))
    local Mon_Arr 
    local Str = ""

    local ArrIndex = Find_Double_Modle_num(playerID)
    if 1 == ArrIndex then
        Mon_Arr = Mon_Mode1_0
        Str = "恭喜队伍一率先击杀所有怪物取得胜利！游戏结束将在10秒后结束~"
    else
        Mon_Arr = Mon_Mode1_2
        Str = "恭喜队伍二率先击杀所有怪物取得胜利！游戏结束将在10秒后结束~"
    end
    if 0 == GetArrRealLen(Mon_Arr) then
        Double_Flag_GameOver = false
        DisplayTextToAll(Str, 6)
        VictoryOfEveryOne()
        Double_GameOver = true
    end
    if(nil ~= _Double_GaneOver_trig)
    then
        DestroyTimerDialog(_Double_GaneOver_trig)
        _Double_GaneOver_trig = nil
    end
end