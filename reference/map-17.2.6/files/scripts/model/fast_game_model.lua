local choosePanelDialog = nil
local timerPanelDialog = nil

local function YuLe_Choose_1()
	Live_model_Choose()
	DestroyTimerDialog(timerPanelDialog)
    timerPanelDialog = nil
end

local function YuLe_Choose_2()
	yule_mode_Choose_1()
	DestroyTimerDialog(timerPanelDialog)
    timerPanelDialog = nil
end

local function chooseYuLeModeTimerOver( )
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
    Live_model_Choose()
end
 
--选择一些娱乐模式
function ChooseYuLeMode()
	DestroyTimerDialog(timerPanelDialog)
	timerPanelDialog = nil
	--local modelType = Jglobals.ModelType
	for i = 0, 3, 1 do
		if(GetPlayerController(Player(i)) == MAP_CONTROL_USER and GetPlayerSlotState(Player(i)) == PLAYER_SLOT_STATE_PLAYING) then
			choosePanelDialog = DialogCreate()
			DialogSetMessage(choosePanelDialog, "娱乐模式选择")
			local trig = CreateTrigger()
			if 1 ~= GetArrRealLen(Player_Index_Arr) then
				TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog, "吃鸡模式", 81))
				TriggerAddAction(trig, YuLe_Choose_1)
			end
			--if modelType > 1 then
				trig = CreateTrigger()
				TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog, "RN大乱斗（测试中）", 82))
				TriggerAddAction(trig, YuLe_Choose_2)
			--end
--[[ 			--双人闯关模式
			if 2 == GetArrRealLen(Player_Index_Arr) or 4 == GetArrRealLen(Player_Index_Arr) then
				trig = CreateTrigger()
				TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog, "双人闯关模式", 83))
				TriggerAddAction(trig, Double_Modle_Choose)
			end ]]

	--[[ 		trig = CreateTrigger()
			TriggerRegisterDialogButtonEvent(trig, DialogAddButton(choosePanelDialog, "无限透支（炸圈日常）", 83))
			TriggerAddAction(trig, YuLe_Choose_2) ]]
            DialogDisplay(Player(i), choosePanelDialog, true)
            break
		end
    end
    local timer = CreateTimer()
	timerPanelDialog = CreateTimerDialog(timer)
	TimerDialogSetTitle(timerPanelDialog, "选择娱乐模式时间")
	TimerDialogDisplay(timerPanelDialog, true)
	TimerStart(timer, 10, false, chooseYuLeModeTimerOver)
end