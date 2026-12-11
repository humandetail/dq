require "scripts.model.MapData"
local choosePanelDialog = nil
local timerPanelDialog = nil
local choosePanelDialog_2 = nil
local timerPanelDialog_2 = nil

--难度  		7极限难度
GAME_LEVEL = 1
--1:无尽 2：深渊
GAME_MODE_CHOOSE = 0
--1:个人 2：团队 3:娱乐生存 4:RN大乱斗  5双人闯关模式（娱乐）6极限模式 7精锐模式
GAME_ENDLESS_TYPE = 0 

--极限模式层数
JiXian_LEVEL = 0
--精锐模式难度
JingRui_LEVEL = 0

--选择模式的玩家
GameChoosePlayerID = 0

--------------------------------------------------选择模式-----------------------------------------------
local function endless_mode_Choose_1()
    GAME_ENDLESS_TYPE = 1
    DisplayTextToAll("|cffffcc00主机选择了|r|cffEE7621个人模式|r|cffffcc00，游戏开始后玩家各自为战，各自计算怪物上限（包括无尽）,神秘商店分开计算，关闭共享购买，R卡兑换商店提前5波开启。|r", 12)
    ChooseLvHandler()
    DestroyTimerDialog(timerPanelDialog_2)
	timerPanelDialog_2 = nil
end
local function endless_mode_Choose_2()
    GAME_ENDLESS_TYPE = 2
	DisplayTextToAll("|cffffcc00主机选择了|r|cffEE7621团队模式|r|cffffcc00，游戏开始后玩家同生共死，共同计算怪物上限（包括无尽）。|r", 8)
	ChooseLvHandler()
	DestroyTimerDialog(timerPanelDialog_2)
	timerPanelDialog_2 = nil
end

local function endless_mode_Choose_3()
	ChooseYuLeMode()
	DestroyTimerDialog(timerPanelDialog_2)
    timerPanelDialog_2 = nil
end

local function endless_mode_Choose_4()
	Double_Modle_Choose()
	DestroyTimerDialog(timerPanelDialog_2)
    timerPanelDialog_2 = nil
end

local function chooseEndlessModeTimerOver( )
	DestroyTimer(GetExpiredTimer())
	for i = 0, 3, 1 do
		DialogDisplay(Player(i), choosePanelDialog_2, false)
	end
	DialogDestroy(choosePanelDialog_2)
	if(nil == timerPanelDialog_2) then
		return
	end
	DestroyTimerDialog(timerPanelDialog_2)
	timerPanelDialog_2 = nil
	endless_mode_Choose_1()
end

local function ChooseEndlessMode( )
	for i = 0, 3, 1 do
		if(GetPlayerController(Player(i)) == MAP_CONTROL_USER and GetPlayerSlotState(Player(i)) == PLAYER_SLOT_STATE_PLAYING) then
			choosePanelDialog_2 = DialogCreate()
			DialogSetMessage(choosePanelDialog_2, "无尽模式选择")
			local trig = CreateTrigger()
			TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog_2, "个人模式（各凭本事）", 81))
			TriggerAddAction(trig, endless_mode_Choose_1)
			if(1 ~= GetArrRealLen(Player_Index_Arr))then
				trig = CreateTrigger()
				TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog_2, "团队模式（同生共死）", 82))
				TriggerAddAction(trig, endless_mode_Choose_2)
			end
			trig = CreateTrigger()
			TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog_2, "娱乐模式（不断丰富中）", 83))
			TriggerAddAction(trig, endless_mode_Choose_3)
			-----------------
			--双人闯关模式
			if 2 == GetArrRealLen(Player_Index_Arr) or 4 == GetArrRealLen(Player_Index_Arr) then
				trig = CreateTrigger()
				TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog_2, "双人模式（闯关）", 84))
				TriggerAddAction(trig, endless_mode_Choose_4)
			end
			-------------
            DialogDisplay(Player(i), choosePanelDialog_2, true)
            break
		end
    end
    local timer = CreateTimer()
	timerPanelDialog_2 = CreateTimerDialog(timer)
	TimerDialogSetTitle(timerPanelDialog_2, "选择无尽模式时间")
	TimerDialogDisplay(timerPanelDialog_2, true)
	TimerStart(timer, 10, false, chooseEndlessModeTimerOver)
end

------------------------------------------选择无尽或深渊------------------------------------------------
local function mode_Choose_1()
    GAME_MODE_CHOOSE = 1
	DisplayTextToAll("|cffffcc00主机选择了无尽模式，通关最终BOSS后你们将进入无尽。|r", 8)
    DestroyTimerDialog(timerPanelDialog_2)
	timerPanelDialog_2 = nil
	--吃鸡模式暂时注掉
	-- if(1 == GetArrRealLen(Player_Index_Arr)) then
	-- 	GAME_ENDLESS_TYPE = 1
	-- 	ChooseLvHandler()
	-- else
	-- 	ChooseEndlessMode()
	-- end
	ChooseEndlessMode()
end
local function mode_Choose_2()
    GAME_MODE_CHOOSE = 2
    GAME_ENDLESS_TYPE = 2
	DisplayTextToAll("|cffffcc00主机选择了深渊模式，通关最终BOSS后你们将进入深渊。|r", 8)
	DestroyTimerDialog(timerPanelDialog_2)
    timerPanelDialog_2 = nil
    ChooseLvHandler()
end

local function chooseModeTimerOver( )
	DestroyTimer(GetExpiredTimer())
	for i = 0, 3, 1 do
		DialogDisplay(Player(i), choosePanelDialog_2, false)
	end
	DialogDestroy(choosePanelDialog_2)
	if(nil == timerPanelDialog_2) then
		return
	end
	DestroyTimerDialog(timerPanelDialog_2)
	timerPanelDialog_2 = nil
	mode_Choose_1()
end

local function ChooseAbyssOrEndless( )
	for i = 0, 3, 1 do
		if(GetPlayerController(Player(i)) == MAP_CONTROL_USER and GetPlayerSlotState(Player(i)) == PLAYER_SLOT_STATE_PLAYING) then
			choosePanelDialog_2 = DialogCreate()
			DialogSetMessage(choosePanelDialog_2, "模式选择")
			local trig = CreateTrigger()
			TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog_2, "无尽", 81))
			TriggerAddAction(trig, mode_Choose_1)
			trig = CreateTrigger()
			TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog_2, "深渊", 82))
			TriggerAddAction(trig, mode_Choose_2)
			trig = CreateTrigger()
            DialogDisplay(Player(i), choosePanelDialog_2, true)
            break
		end
    end
    local timer = CreateTimer()
	timerPanelDialog_2 = CreateTimerDialog(timer)
	TimerDialogSetTitle(timerPanelDialog_2, "选择模式时间")
	TimerDialogDisplay(timerPanelDialog_2, true)
	TimerStart(timer, 10, false, chooseModeTimerOver)
end

---------------------------------------精锐模式选择难度--------------------------------------------------
local function JingRuiChoose(lv)
	if not lv then lv = 1 end
	if 1 > lv then lv = 1 end
	if 9 < lv then lv = 9 end

	if lv > DZAIP_GetJingRuiLV(Player(i)) + 1 then
		DisplayTextToPlayer(Player(GameChoosePlayerID), 0, 0, "|cffffcc00需要通关上一难度")
		ChooseJingRuiLevel()
	else
		JingRui_LEVEL = lv
		DisplayTextToAll("|cffffcc00当前难度为精锐模式N" .. JingRui_LEVEL .. ",该模式击杀肉山boss后结束。|r", 8)
		DisplayTextToAll("1,|cffffcc00通关提示：精锐模式每次通关有概率获得成品的装备（不同难度装备加成不同）|r", 8)
		DisplayTextToAll("2,|cffffcc00难度较大，大家请小心。|r", 8)
		DestroyTimerDialog(timerPanelDialog_2)
		timerPanelDialog_2 = nil
		ChooseLvHandler()
	end
end

local function chooseJingRuiModeTimerOver( )
	DestroyTimer(GetExpiredTimer())
	for i = 0, 3, 1 do
		DialogDisplay(Player(i), choosePanelDialog_2, false)
	end
	DialogDestroy(choosePanelDialog_2)
	if(nil == timerPanelDialog_2) then
		return
	end
	DestroyTimerDialog(timerPanelDialog_2)
	timerPanelDialog_2 = nil
	JingRuiChoose()
end

function ChooseJingRuiLevel()
	local JingRuiFuncArr = {}
	for i = 1, 9 do
		JingRuiFuncArr[i] = function()
			local lv = i
			JingRuiChoose(lv)
		end
	end
	for i = 0, 3, 1 do
		if(GetPlayerController(Player(i)) == MAP_CONTROL_USER and GetPlayerSlotState(Player(i)) == PLAYER_SLOT_STATE_PLAYING) then
			choosePanelDialog_2 = DialogCreate()
			DialogSetMessage(choosePanelDialog_2, "难度选择")
			for lv = 1, 9 do
				local trig = CreateTrigger()
				local text = "精锐模式-难度" .. lv
				if lv > DZAIP_GetJingRuiLV(Player(i)) + 1 then
					text = text .. "(需要通关上一难度)"
				end
				TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog_2, text, 80 + lv))
				TriggerAddAction(trig, JingRuiFuncArr[lv])
			end
            DialogDisplay(Player(i), choosePanelDialog_2, true)
			break
		end
    end
end

---------------------------------------------------第一次选择-----------------------------------------------
local function LevelChoose_1()
    GAME_LEVEL = 1
    GAME_ENDLESS_TYPE = 2
	DisplayTextToAll("|cffffcc00当前难度为简单。|r", 8)
	DestroyTimerDialog(timerPanelDialog)
    timerPanelDialog = nil
    ChooseLvHandler()
end
local function LevelChoose_2()
    GAME_LEVEL = 2
    GAME_ENDLESS_TYPE = 2
	DisplayTextToAll("|cffffcc00当前难度为普通。|r", 8)
	DestroyTimerDialog(timerPanelDialog)
    timerPanelDialog = nil
    ChooseLvHandler()
end

local function LevelChoose_3()
    GAME_LEVEL = 3
    GAME_MODE_CHOOSE = 1
	DisplayTextToAll("|cffffcc00当前难度为困难，该难度可以进入无尽。|r", 8)
    DestroyTimerDialog(timerPanelDialog)
	timerPanelDialog = nil
	--吃鸡模式暂时注掉
	-- if(1 == GetArrRealLen(Player_Index_Arr)) then
	-- 	GAME_ENDLESS_TYPE = 1
	-- 	ChooseLvHandler()
	-- else
	-- 	ChooseEndlessMode()
	-- end
	ChooseEndlessMode()
end

local function LevelChoose_4()
	GAME_LEVEL = 4
	DisplayTextToAll("|cffffcc00当前难度为噩梦，该难度可以进入无尽或深渊。|r", 8)
    DestroyTimerDialog(timerPanelDialog)
    timerPanelDialog = nil
    ChooseAbyssOrEndless()
end

local function LevelChoose_5()
    GAME_LEVEL = 5
    GAME_MODE_CHOOSE = 2
    GAME_ENDLESS_TYPE = 2
	DisplayTextToAll("|cffffcc00当前难度为地狱，该难度可以进入深渊。|r", 8)
	DestroyTimerDialog(timerPanelDialog)
    timerPanelDialog = nil
    ChooseLvHandler()
end

local function Fast_Model_Data()
	time_of_space = MapData.Fast_time_of_space
	time_of_show = MapData.Fast_time_of_show
	time_of_show_rate = MapData.Fast_time_of_show_rate
	time_of_delay_show = MapData.Fast_time_of_delay_show
	CDTime = 120
end

local japi = require "jass.japi"
local function LevelChoose_6()
    GAME_LEVEL = 6
	GAME_MODE_CHOOSE = 1
	
	DisplayTextToAll("|cffffcc00当前难度为疾速，该难度可以进入无尽。|r", 8)

	DisplayTextToAll("|cffffcc00主机选择了|r|cffEE7621疾速模式，该模式特性如下：|r", 8)
    DisplayTextToAll("1、|cffffcc00出兵速度加倍，节奏无比紧凑。|r", 8)
    DisplayTextToAll("2、|cffffcc00通用熟练度以及积分额外增加50%。|r", 8)
	DisplayTextToAll("3、|cffffcc00挑战商店冷却时间减半。|r", 8)
	DisplayTextToAll("4、|cffffcc00难度较大，大家请小心。|r", 8)
	Fast_Model_Data()
	DestroyTimerDialog(timerPanelDialog)
    timerPanelDialog = nil
	ChooseEndlessMode()

	J001_J006_Time = J001_J006_Time * 0.7
	for key, unit in pairs(Player_Build_Unit) do
		japi.EXSetAbilityDataReal(japi.EXGetUnitAbility(unit, GetId("J001")), 1, 105, J001_J006_Time)
	end
end


local function LevelChoose_7()
    GAME_LEVEL = 7
    GAME_ENDLESS_TYPE = 6
	DisplayTextToAll("|cffffcc00当前难度为极限模式-"..JiXian_LEVEL..",该模式击杀肉山boss后结束。|r", 8)
	DisplayTextToAll("1、|cffffcc00在极限模式中，每通关一层极限，英雄伤害增加10%。|r", 8)
    DisplayTextToAll("2、|cffffcc00极限模式中新增极限挑战商店。|r", 8)
	DisplayTextToAll("3、|cffffcc00难度较大，大家请小心。|r", 8)
	DisplayTextToAll("4、|cffffcc00指令 -jx 来查询极限层数及伤害加成。|r", 8)
	DestroyTimerDialog(timerPanelDialog)
    timerPanelDialog = nil
    ChooseLvHandler()
end

local function LevelChoose_8()
	if 50 > JiXian_LEVEL then
		DisplayTextToPlayer(Player(GameChoosePlayerID), 0, 0, "|cffffcc00开放条件：需要通关极限50以上")
		ChooseLvShow()
	else
		GAME_LEVEL = 8
		GAME_ENDLESS_TYPE = 7
		DestroyTimerDialog(timerPanelDialog)
		timerPanelDialog = nil
		
		ChooseJingRuiLevel()
		local timer = CreateTimer()
		timerPanelDialog_2 = CreateTimerDialog(timer)
		TimerDialogSetTitle(timerPanelDialog_2, "选择难度时间")
		TimerDialogDisplay(timerPanelDialog_2, true)
		TimerStart(timer, 10, false, chooseJingRuiModeTimerOver)
	end
end

local function chooseLvTimerOver( )
	DestroyTimer(GetExpiredTimer())
	for i = 0, 3, 1 do
		DialogDisplay(Player(i), choosePanelDialog, false)
	end
	DialogDestroy(choosePanelDialog)
	if(nil == timerPanelDialog) then
		return
	end
	DestroyTimerDialog(timerPanelDialog)
	timerPanelDialog = nil
	LevelChoose_1()
end

function ChooseLvShow()
	local chooseLevel = true
	local JX_Num
	for i = 0, 3, 1 do
		if(chooseLevel and GetPlayerController(Player(i)) == MAP_CONTROL_USER and GetPlayerSlotState(Player(i)) == PLAYER_SLOT_STATE_PLAYING) then
			GameChoosePlayerID = i

			choosePanelDialog = DialogCreate()
			DialogSetMessage(choosePanelDialog, "难度选择")
			DisplayTextToPlayer(Player(GameChoosePlayerID), 0, 0, "|cffffcc00请选择难度...|r")
			local trig = CreateTrigger()
			TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog, "简单", 81))
			TriggerAddAction(trig, LevelChoose_1)
			trig = CreateTrigger()
			TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog, "普通", 82))
			TriggerAddAction(trig, LevelChoose_2)
			trig = CreateTrigger()
			TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog, "困难（无尽）", 83))
			TriggerAddAction(trig, LevelChoose_3)
			trig = CreateTrigger()
			TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog, "噩梦（无尽或深渊）", 84))
			TriggerAddAction(trig, LevelChoose_4)
			trig = CreateTrigger()
			TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog, "地狱（深渊）", 85))
			TriggerAddAction(trig, LevelChoose_5)
			trig = CreateTrigger()
			TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog, SetTextColor("疾速（无尽）",2), 86))
			TriggerAddAction(trig, LevelChoose_6)

			if GameChoosePlayerID == 0 then
				JX_Num = Jglobals.JX_NUM_0 + 1
			elseif GameChoosePlayerID == 1 then
				JX_Num = Jglobals.JX_NUM_1 + 1
			elseif GameChoosePlayerID == 2 then
				JX_Num = Jglobals.JX_NUM_2 + 1
			elseif GameChoosePlayerID == 3 then
				JX_Num = Jglobals.JX_NUM_3 + 1
			end
			trig = CreateTrigger()
			TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog, SetTextColor("极限模式-"..JX_Num ,6), 87))
			TriggerAddAction(trig, LevelChoose_7)
			JiXian_LEVEL = JX_Num
			if MapData.MaxJiXian < JiXian_LEVEL then
				JiXian_LEVEL = MapData.MaxJiXian
			end
			
			local name = "精锐模式"
			if 50 > JiXian_LEVEL then
				name = name .. "（需要极限50）"
			end
			trig = CreateTrigger()
			TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog, SetTextColor(name, 6), 88))
			TriggerAddAction(trig, LevelChoose_8)

			DialogDisplay(Player(GameChoosePlayerID), choosePanelDialog, true)
			chooseLevel = false
		elseif(false == chooseLevel) then
			DisplayTextToPlayer(Player(i), 0, 0, "|cffffcc00等待主机选取难度...|r")
		end
	end
end

function ChooseGameLevel()
	--简单 团队
	if(1001 == Jglobals.GAME_MODE) then
		GAME_LEVEL = 1
		GAME_ENDLESS_TYPE = 2
		DisplayTextToAll("|cffffcc00当前难度为简单。|r", 8)
		ChooseLvHandler()
		return
	--普通 团队
	elseif(1002 == Jglobals.GAME_MODE) then
		GAME_LEVEL = 2
		GAME_ENDLESS_TYPE = 2
		DisplayTextToAll("|cffffcc00当前难度为普通。|r", 8)
		ChooseLvHandler()
		return
	--困难 个人 无尽
	elseif(1003 == Jglobals.GAME_MODE or (1 == GetArrRealLen(Player_Index_Arr) and 1004 == Jglobals.GAME_MODE)) then
		GAME_LEVEL = 3
		GAME_MODE_CHOOSE = 1
		GAME_ENDLESS_TYPE = 1
		DisplayTextToAll("|cffffcc00当前难度为困难，模式为个人无尽。|r", 8)
		ChooseLvHandler()
		return
	--困难 团队 无尽
	elseif(1004 == Jglobals.GAME_MODE) then
		GAME_LEVEL = 3
		GAME_MODE_CHOOSE = 1
		GAME_ENDLESS_TYPE = 2
		DisplayTextToAll("|cffffcc00当前难度为困难，模式为团队无尽。|r", 8)
		ChooseLvHandler()
		return
	--噩梦 个人 无尽
	elseif(1005 == Jglobals.GAME_MODE or (1 == GetArrRealLen(Player_Index_Arr) and 1006 == Jglobals.GAME_MODE)) then
		GAME_LEVEL = 4
		GAME_MODE_CHOOSE = 1
		GAME_ENDLESS_TYPE = 1
		DisplayTextToAll("|cffffcc00当前难度为噩梦，模式为个人无尽。|r", 8)
		ChooseLvHandler()
		return
	--噩梦 团队 无尽
	elseif(1006 == Jglobals.GAME_MODE) then
		GAME_LEVEL = 4
		GAME_MODE_CHOOSE = 1
		GAME_ENDLESS_TYPE = 2
		DisplayTextToAll("|cffffcc00当前难度为噩梦，模式为团队无尽。|r", 8)
		ChooseLvHandler()
		return
	--噩梦 团队 深渊
	elseif(1007 == Jglobals.GAME_MODE) then
		GAME_LEVEL = 4
		GAME_MODE_CHOOSE = 2
		GAME_ENDLESS_TYPE = 2
		DisplayTextToAll("|cffffcc00当前难度为噩梦，模式为深渊。|r", 8)
		ChooseLvHandler()
		return
	--地狱 团队 深渊
	elseif(1008 == Jglobals.GAME_MODE) then
		GAME_LEVEL = 5
		GAME_MODE_CHOOSE = 2
		GAME_ENDLESS_TYPE = 2
		DisplayTextToAll("|cffffcc00当前难度为地狱，模式为深渊。|r", 8)
		ChooseLvHandler()
		return
	--疾速 个人 无尽
	elseif(1009 == Jglobals.GAME_MODE or (1 == GetArrRealLen(Player_Index_Arr) and 1010 == Jglobals.GAME_MODE)) then
		GAME_LEVEL = 6
		GAME_MODE_CHOOSE = 1
		GAME_ENDLESS_TYPE = 1
		DisplayTextToAll("|cffffcc00当前难度为疾速难度，模式为个人无尽。|r", 8)
		ChooseLvHandler()
		return
	--疾速 团队 无尽
	elseif(1010 == Jglobals.GAME_MODE) then
		GAME_LEVEL = 6
		GAME_MODE_CHOOSE = 1
		GAME_ENDLESS_TYPE = 2
		DisplayTextToAll("|cffffcc00当前难度为疾速难度，模式为团队无尽。|r", 8)
		ChooseLvHandler()
		return
	end

	ChooseLvShow()
	local timer = CreateTimer()
	timerPanelDialog = CreateTimerDialog(timer)
	TimerDialogSetTitle(timerPanelDialog, "选择难度时间")
	TimerDialogDisplay(timerPanelDialog, true)
	TimerStart(timer, 15, false, chooseLvTimerOver)
end