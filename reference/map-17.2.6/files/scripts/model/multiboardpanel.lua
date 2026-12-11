Multiboard_Max_Num = 60
local trigger
Multiboard_panel = nil
Multiboard_Players_Value = {}
Multiboard_Players_kills = {}
AddKillNum_Players = {}
local Multiboard_Player_Name = {}

local function Multiboard_InitPlayerName()
	local name
	local tempName
	local fontSize = 20
	local lenInByte
	local width
	local curByte
	local byteCount
	for u, playerID in pairs(Player_Index_Arr) do
		name = GetPlayerName(Player(playerID))
		tempName = ""
		lenInByte = #name
		width = 0
		curByte = 0
		byteCount = 0
		for i = 1, lenInByte do
			curByte = string.byte(name, i)
			byteCount = 1
			if curByte>0 and curByte<=127 then
				byteCount = 1
			elseif curByte>=192 and curByte<223 then
				byteCount = 2
			elseif curByte>=224 and curByte<239 then
				byteCount = 3
			elseif curByte>=240 and curByte<=247 then
				byteCount = 4
			end

			tempName = tempName .. string.sub(name, i, i+byteCount-1)
			i = i + byteCount -1

			if byteCount == 1 then
				width = width + fontSize * 1.4
			else
				width = width + fontSize
			end

			if(380 < width) then
				tempName = tempName .. ".."
				break
			end
		end
		--DisplayTextToAll("" .. width, 2)
		Multiboard_Player_Name[playerID + 1] = tempName
	end
end

function Multiboard_initPanel()
	Multiboard_InitPlayerName()
	Multiboard_panel = CreateLeaderboard()
	local modeString = ""
	if(1 == GAME_MODE_CHOOSE) then
		modeString = "无尽 "
	elseif(2 == GAME_MODE_CHOOSE) then
		modeString = "深渊 "
	end
	if(1 == GAME_ENDLESS_TYPE) then
		Multiboard_Update_Mode_1()
		modeString = modeString .. "个人 "
	elseif(2 == GAME_ENDLESS_TYPE) then
		Multiboard_Update_Mode_2()
		modeString = modeString .. "团队 "
	elseif(3 == GAME_ENDLESS_TYPE) then
		Multiboard_Update_Mode_1()
		modeString = modeString .. "生存 "
	elseif(4 == GAME_ENDLESS_TYPE) then
		Multiboard_Update_Mode_1()
		modeString = modeString .. "娱乐 "
	elseif(5 == GAME_ENDLESS_TYPE) then
		Multiboard_Update_DouvleModle()
		modeString = modeString .. "双人 "
	elseif(6 == GAME_ENDLESS_TYPE) then
		Multiboard_Update_Mode_1()
		modeString = modeString .. "极限 "
	elseif(7 == GAME_ENDLESS_TYPE) then
		Multiboard_Update_Mode_1()
		modeString = modeString .. "精锐 "
	end
	if(1 == GAME_LEVEL) then
		modeString = modeString .. "简单"
	elseif(2 == GAME_LEVEL) then
		modeString = modeString .. "普通"
	elseif(3 == GAME_LEVEL) then 
		modeString = modeString .. "困难"
	elseif(4 == GAME_LEVEL) then
		modeString = modeString .. "噩梦"
	elseif(5 == GAME_LEVEL) then
		modeString = modeString .. "地狱"
	elseif(6 == GAME_LEVEL) then
		modeString = modeString .. "疾速"
	elseif(7 == GAME_LEVEL) then
		modeString = modeString .. JiXian_LEVEL.."层"
	elseif(8 == GAME_LEVEL) then
		modeString = modeString .. "难度" .. JingRui_LEVEL
	end
	LeaderboardAddItem(Multiboard_panel, "|cffffcc00" .. modeString .. "|r", 0, Player(10))
	LeaderboardSetItemStyle(Multiboard_panel, LeaderboardGetPlayerIndex(Multiboard_panel, Player(10)), true, false, false)
	LeaderboardDisplay(Multiboard_panel, true)
end

function Multiboard_Update_Mode_1()
	LeaderboardClear(Multiboard_panel)
	LeaderboardSetLabel(Multiboard_panel, "杀敌榜")
	LeaderboardSetStyle(Multiboard_panel, false, true, true, false)
	local playerNum = 0
	for i, v in pairs(Player_Index_Arr) do
		playerNum = playerNum + 1
	end
	LeaderboardSetSizeByItemCount(Multiboard_panel, playerNum)
	-- 怪物最大数量
	Multiboard_Max_Num = 70
	--单人玩家的个人模式上线+30
	if(1 == playerNum) then
		Multiboard_Max_Num = Multiboard_Max_Num + 30
	end
	for i, v in pairs(Player_Index_Arr) do
		LeaderboardAddItem(Multiboard_panel, Multiboard_Player_Name[v + 1], 0, Player(v))
		PlayerSetLeaderboard(Player(v), Multiboard_panel)
		Multiboard_Players_Value[#Multiboard_Players_Value + 1] = 0 
		Multiboard_Players_kills[#Multiboard_Players_kills + 1] = 0 
	end
	Multiboard_CheckNum_Mode_1()
	trigger = CreateTrigger()
	TriggerRegisterTimerEventPeriodic(trigger, 2)
    TriggerAddAction(trigger, Multiboard_CheckNum_Mode_1)
end
function Multiboard_Update_Mode_2()
	LeaderboardClear(Multiboard_panel)
	LeaderboardSetLabel(Multiboard_panel, "杀敌榜")
	LeaderboardSetStyle(Multiboard_panel, false, true, true, false)
	local playerNum = 0
	for i, v in pairs(Player_Index_Arr) do
		playerNum = playerNum + 1
	end
	LeaderboardSetSizeByItemCount(Multiboard_panel, playerNum + 1)
	-- 怪物最大数量
	Multiboard_Max_Num = 40 + 30 * playerNum
	for i, v in pairs(Player_Index_Arr) do
		LeaderboardAddItem(Multiboard_panel, Multiboard_Player_Name[v + 1], 0, Player(v))
		PlayerSetLeaderboard(Player(v), Multiboard_panel)
		Multiboard_Players_Value[#Multiboard_Players_Value + 1] = 0 
		Multiboard_Players_kills[#Multiboard_Players_kills + 1] = 0 
	end
	LeaderboardAddItem(Multiboard_panel, "", 0, Player(11))
	LeaderboardSetItemStyle(Multiboard_panel, LeaderboardGetPlayerIndex(Multiboard_panel, Player(11)), true, false, false)
	Multiboard_CheckNum_Mode_2()
	trigger = CreateTrigger()
	TriggerRegisterTimerEventPeriodic(trigger, 2)
    TriggerAddAction(trigger, Multiboard_CheckNum_Mode_2)
end


--双人
function Multiboard_CheckNum_Double_Modle()
	local fail_players = {}
	local player_mon_arr
	local subNum
	local maxCount = Multiboard_Max_Num
	local curNum
	local space
	for i, tab in pairs(Player_Index_Arr_Double) do
		for b, playerid in pairs(tab) do
			if 2 == i then
				player_mon_arr = Mon_Mode1_2
			else
				player_mon_arr = Mon_Mode1_0
			end

			curNum = 0
			space = 0
		   for n,m in pairs(player_mon_arr) do
			   if m ~= nil then
				   space = math.floor(GetUnitPointValue(m))
				   curNum = curNum + space
			   end
		   end
		   for i, v in pairs(Player_Index_Arr) do
			   if CheckPlayerHasShopItem(v, "BOXITEM009") then
				   maxCount = maxCount + 5
				   break
			   end
		   end
		   subNum = maxCount - curNum
		   if(0 > subNum) then
			   colorSTR = "EE0000"
		   elseif(8 > subNum) then
			   colorSTR = "EE7621"
		   else
			   colorSTR = "66CD00"
		   end
   
		   LeaderboardSetItemLabel(Multiboard_panel, LeaderboardGetPlayerIndex(Multiboard_panel, Player(playerid)), 
		   Multiboard_Player_Name[playerid + 1] .. "|cffFFFFFF（|r|cff" .. colorSTR .. curNum .. "|r|cffFFFFFF/" .. maxCount .. "）|r")
		   if(0 > subNum) then
			   fail_players[#fail_players + 1] = playerid
		   end
		end
--[[ 		if 2 <= num then
			player_mon_arr = Mon_Mode1_3
		else
			player_mon_arr = Mon_Mode1_0
		end
		num = num + 1

		 curNum = 0
		 space = 0
		for n,m in pairs(player_mon_arr) do
			if m ~= nil then
				space = math.floor(GetUnitPointValue(m))
				curNum = curNum + space
			end
		end
		subNum = maxCount - curNum
		if(0 > subNum) then
			colorSTR = "EE0000"
		elseif(8 > subNum) then
			colorSTR = "EE7621"
		else
			colorSTR = "66CD00"
		end

		LeaderboardSetItemLabel(Multiboard_panel, LeaderboardGetPlayerIndex(Multiboard_panel, Player(v)), 
		Multiboard_Player_Name[v + 1] .. "|cffFFFFFF（|r|cff" .. colorSTR .. curNum .. "|r|cffFFFFFF/" .. maxCount .. "）|r")
		if(0 > subNum) then
			fail_players[#fail_players + 1] = v
		end ]]
	end
	return fail_players
end

---[[
function Multiboard_Update_DouvleModle()
	LeaderboardClear(Multiboard_panel)
	LeaderboardSetLabel(Multiboard_panel, "杀敌榜")
	LeaderboardSetStyle(Multiboard_panel, false, true, true, false)
	local playerNum = 0
	for i, v in pairs(Player_Index_Arr_Double) do
		playerNum = playerNum + #v
	end
	LeaderboardSetSizeByItemCount(Multiboard_panel, playerNum + 1)
	-- 怪物最大数量
	Multiboard_Max_Num = 40
	local num = 1
	for i, tab in pairs(Player_Index_Arr_Double) do
		for n, playerid in pairs(tab) do
			if 2 == num then
				LeaderboardAddItem(Multiboard_panel, "|cffffcc00-----------------|r", 0, Player(11))
				LeaderboardSetItemStyle(Multiboard_panel, LeaderboardGetPlayerIndex(Multiboard_panel, Player(11)), true, false, false)
				PlayerSetLeaderboard(Player(11), Multiboard_panel)
				num = 3
			end

			LeaderboardAddItem(Multiboard_panel, Multiboard_Player_Name[playerid + 1], 0, Player(playerid))
			PlayerSetLeaderboard(Player(playerid), Multiboard_panel)
			Multiboard_Players_Value[#Multiboard_Players_Value + 1] = 0 
			Multiboard_Players_kills[#Multiboard_Players_kills + 1] = 0 

		end

		num = num + 1
	end
--[[ 	if 2 >= playerNum then
		for i, v in ipairs(Player_Index_Arr) do
			LeaderboardAddItem(Multiboard_panel, Multiboard_Player_Name[v + 1], 0, Player(v))
			PlayerSetLeaderboard(Player(v), Multiboard_panel)
			Multiboard_Players_Value[#Multiboard_Players_Value + 1] = 0 
		end

	else
		local num = 0
		for i, v in ipairs(Player_Index_Arr) do
			if 2 == num then
				LeaderboardAddItem(Multiboard_panel, "|cffffcc00-----------------|r", 0, Player(11))
				LeaderboardSetItemStyle(Multiboard_panel, LeaderboardGetPlayerIndex(Multiboard_panel, Player(11)), true, false, false)
				PlayerSetLeaderboard(Player(11), Multiboard_panel)
			end
			LeaderboardAddItem(Multiboard_panel, Multiboard_Player_Name[v + 1], 0, Player(v))
			PlayerSetLeaderboard(Player(v), Multiboard_panel)
			Multiboard_Players_Value[#Multiboard_Players_Value + 1] = 0 
			num = num + 1
		end
	end ]]
	Multiboard_CheckNum_Double_Modle()
	trigger = CreateTrigger()
	TriggerRegisterTimerEventPeriodic(trigger, 2)
    TriggerAddAction(trigger, Multiboard_CheckNum_Double_Modle)
end
 --]]
local Multiboard_Abyss_data = {}
function Multiboard_ResetPlayer(player)
	if(2 == Game_Mode) then
		local index = IsInTable(GetPlayerId(player), Multiboard_Abyss_data)
		MultiboardSetItemValue( MultiboardGetItem(Multiboard_panel, index, 1), "|cFFF00000退出|r" )
		return
	end
	LeaderboardRemovePlayerItem(Multiboard_panel, player)
	local playerNum = 0
	for i, v in pairs(Player_Index_Arr) do
		playerNum = playerNum + 1
	end
	LeaderboardSetSizeByItemCount(Multiboard_panel, playerNum + 1)
	if(2 == GAME_ENDLESS_TYPE and 0 == Game_Mode) then
		Multiboard_Max_Num = 40 + 30 * playerNum
	end
end
--个人
function Multiboard_CheckNum_Mode_1()
	local fail_players = {}
	local player_mon_arr
	local subNum
	local maxCount = Multiboard_Max_Num
	for i, v in pairs(Player_Index_Arr) do
		maxCount = Multiboard_Max_Num
		if(0 == v) then
            player_mon_arr = Mon_Mode1_0
        elseif(1 == v) then
            player_mon_arr = Mon_Mode1_1
        elseif(2 == v) then
            player_mon_arr = Mon_Mode1_2
        elseif(3 == v) then
            player_mon_arr = Mon_Mode1_3
		end
		local curNum = 0
		local space = 0
		for n,m in pairs(player_mon_arr) do
			if m ~= nil then
				space = math.floor(GetUnitPointValue(m))
				curNum = curNum + space
			end
		end
		if(1 == Game_Mode and CheckPlayerHasShopItem(v, "SHOPITEM08") and CheckPlayerHasZanZhu(v))then
			maxCount = maxCount + 10
		end
		if CheckPlayerHasShopItem(v, "BOXITEM009") then
			maxCount = maxCount + 5
		end
		subNum = maxCount - curNum
		if(0 > subNum) then
			colorSTR = "EE0000"
		elseif(8 > subNum) then
			colorSTR = "EE7621"
		else
			colorSTR = "66CD00"
		end

		LeaderboardSetItemLabel(Multiboard_panel, LeaderboardGetPlayerIndex(Multiboard_panel, Player(v)), 
		Multiboard_Player_Name[v + 1] .. "|cffFFFFFF（|r|cff" .. colorSTR .. curNum .. "|r|cffFFFFFF/" .. maxCount .. "）|r")
		if(0 > subNum) then
			fail_players[#fail_players + 1] = v
		end
	end
	return fail_players
end

--团队
function Multiboard_CheckNum_Mode_2()
	local curNum = 0
	local maxCount = Multiboard_Max_Num
	local space = 0
	local mon_arr_arrs = {Mon_Mode1_0, Mon_Mode1_1, Mon_Mode1_2, Mon_Mode1_3}
	for key, value in pairs(mon_arr_arrs) do
		for i,v in pairs(value) do
			if v ~= nil then
				space = math.floor(GetUnitPointValue(v))
	--[[ 			if (GetUnitAbilityLevel(v, GetId('T407')) > 0) then
					--DisplayTextToForce(GetPlayersAll(), "加强后造成伤害：")
					space = space + 2
				end ]]
				curNum = curNum + space
			end
		end
	end
	for i, v in pairs(Player_Index_Arr) do
		if(1 == Game_Mode and CheckPlayerHasShopItem(v, "SHOPITEM08") and CheckPlayerHasZanZhu(v))then
			maxCount = maxCount + 10
			break
		end
	end
	for i, v in pairs(Player_Index_Arr) do
		if CheckPlayerHasShopItem(v, "BOXITEM009") then
			maxCount = maxCount + 5
			break
		end
	end
	local colorSTR = ""
	local subNum = maxCount - curNum
	if(0 > subNum) then
		colorSTR = "EE0000"
	elseif(20 > subNum) then
		colorSTR = "EE7621"
	else
		colorSTR = "66CD00"
	end
	LeaderboardSetItemLabel(Multiboard_panel, LeaderboardGetPlayerIndex(Multiboard_panel, Player(11)), 
		"|cffFFFFFF圈内/最大（|r|cff" .. colorSTR .. curNum .. "|r|cffFFFFFF/" .. maxCount .. "）|r")
	if(0 > subNum) then
		return false
	else
		return true
	end
end

function Multiboard_EndLess_Start()
	if(1 == GAME_ENDLESS_TYPE or 3 == GAME_ENDLESS_TYPE or 4 == GAME_ENDLESS_TYPE) then
		Multiboard_Max_Num = 30
	else
		Multiboard_Max_Num = 20 * GetArrRealLen(Player_Index_Arr_Lock)
	end
end

function Multiboard_End_Player(player)
	LeaderboardSetItemLabel(Multiboard_panel, LeaderboardGetPlayerIndex(Multiboard_panel, player), Multiboard_Player_Name[GetPlayerId(player) + 1] .. "|cffFFFFFF（观战）|r")
end

function Multiboard_SetPlayerValue(playerID)
	local index = IsInTable(playerID, Player_Index_Arr)
	if(-1 == index) then
		return
	end
	if nil == AddKillNum_Players[playerID] then
		AddKillNum_Players[playerID] = 1
	end
	Multiboard_Players_Value[index] = Multiboard_Players_Value[index] + 1
	Multiboard_Players_kills[index] = Multiboard_Players_kills[index] + AddKillNum_Players[playerID]
	LeaderboardSetItemValue(Multiboard_panel, LeaderboardGetPlayerIndex(Multiboard_panel, Player(playerID)), Multiboard_Players_kills[index])
end

function AddKillNum(playerID, num)
	if not num or 0 >= num then return end
	local index = IsInTable(playerID, Player_Index_Arr)
	if(-1 == index) then
		return
	end
	Multiboard_Players_kills[index] = Multiboard_Players_kills[index] + num
	LeaderboardSetItemValue(Multiboard_panel, LeaderboardGetPlayerIndex(Multiboard_panel, Player(playerID)), Multiboard_Players_kills[index])
end

--深渊
function Multiboard_Abyss_Start()
	if(nil ~= trigger) then
		DestroyTrigger(trigger)
	end
	DestroyLeaderboard(Multiboard_panel)
	Multiboard_panel = CreateMultiboard()
	MultiboardSetTitleText( Multiboard_panel, "深渊面板" )
	MultiboardSetItemsWidth( Multiboard_panel, 0.08 )
	MultiboardSetColumnCount( Multiboard_panel, 3 )
	MultiboardSetRowCount( Multiboard_panel, GetArrRealLen(Player_Index_Arr) + 1  )
	MultiboardDisplay( Multiboard_panel, true )
	MultiboardSetItemValue( MultiboardGetItem(Multiboard_panel, 0, 0), "玩家" )
	MultiboardSetItemValue( MultiboardGetItem(Multiboard_panel, 0, 1), "伤害" )
	MultiboardSetItemValue( MultiboardGetItem(Multiboard_panel, 0, 2), "援助" )
	local index = 1
	for i, v in pairs(Player_Index_Arr) do
		Multiboard_Abyss_data[index] = v
		MultiboardSetItemValue( MultiboardGetItem(Multiboard_panel, index, 0), GetPlayerNameStr(Player(v)) )
		MultiboardSetItemValue( MultiboardGetItem(Multiboard_panel, index, 1), "0" )
		MultiboardSetItemValue( MultiboardGetItem(Multiboard_panel, index, 2), "0" )
		index = index + 1
	end
	MultiboardSetItemsStyle( Multiboard_panel, true, false )
	MultiboardMinimize(Multiboard_panel, false)
	--MultiboardSuppressDisplay(true)
	Multiboard_Abyss()
	trigger = CreateTrigger()
	TriggerRegisterTimerEventPeriodic(trigger, 2)
	TriggerAddAction(trigger, Multiboard_Abyss)
	LeaderboardSetItemLabel(Multiboard_panel, LeaderboardGetPlayerIndex(Multiboard_panel, Player(11)), "|cffffcc00输出榜（万）|r")
end

function Multiboard_Abyss()
	local damage
	local index
	local damageStr
	for i, v in pairs(Player_Index_Arr) do
		damage = Abyss_Damage[v + 1]
		damageStr = tostring(damage)
		if(4 < #damageStr) then
			damageStr = math.floor(damage / 10000) .. "万"
		end
		index = IsInTable(v, Multiboard_Abyss_data)
		MultiboardSetItemValue( MultiboardGetItem(Multiboard_panel, index, 1), "|cffEE7621" .. damageStr .. "|r" )
		MultiboardSetItemValue( MultiboardGetItem(Multiboard_panel, index, 2), "|cffEE7621" .. Abyss_Help_Count[v + 1] .. "|r" )
		--删除深渊临时称号(删除两个)
		UnitRemoveAbility( J003_Hero[v + 1], GetId('T106'))
		UnitRemoveAbility( J003_Hero[v + 1], GetId('T107'))
	end
	--获取最值
	local Max_Damge = {Arr_Max_Min(Abyss_Damage[1],Abyss_Damage[2],Abyss_Damage[3],Abyss_Damage[4])}
	local Max_Help = {Arr_Max_Min(Abyss_Help_Count[1],Abyss_Help_Count[2],Abyss_Help_Count[3],Abyss_Help_Count[4])}
	--获取被操作单位
	local Unit_Damge = J003_Hero[IsInTable(Max_Damge[1],Abyss_Damage)]
	local Unit_Help = J003_Hero[IsInTable(Max_Help[1],Abyss_Help_Count)]	
	--判断是否有造成伤害是否救援
	if(0 ~= Max_Damge[1] and nil ~= Unit_Damge)then
		UnitAddAbility(Unit_Damge, GetId("T106"))
		UnitMakeAbilityPermanent(Unit_Damge, true, GetId("T106"))
		-- DisplayTextToAll("Max_Min_Damge  " .. Max_Min_Damge[1] , 30)
	end
	--如果最强援助与输出机器同一个人，显示输出机器
	if(Unit_Damge ~= Unit_Help and 0 ~= Max_Help[1] and nil ~= Unit_Help) then 
		UnitAddAbility(Unit_Damge, GetId("T107"))
		UnitMakeAbilityPermanent(Unit_Damge, true, GetId("T107"))
	end
end

function PlayerSetOneFight(playerID)
	local unit = Player_Build_Unit[playerID + 1]
	UnitRemoveAbility(unit, GetId('T062'))
	UnitAddAbility(unit, GetId('J102'))
	UnitMakeAbilityPermanent( unit, true, GetId("J102") )
end

local overdraft_count = {0,0,0,0}
local overdraft_showTxt = {nil, nil, nil, nil}
local overdraft_font_color = {{60, 179, 113}, {60, 179, 113}, {60, 179, 113}, {60, 179, 113}}
function OverdraftShow(playerID, TZD)
	overdraft_count[playerID + 1]  = overdraft_count[playerID + 1] + TZD
	local showTxt
	local color = overdraft_font_color[playerID + 1]
	if(nil == overdraft_showTxt[playerID + 1]) then
		local showLoc = pos_arr_monster_start[playerID]
		showTxt = CreateTextTag()
		SetTextTagText(showTxt, "透支点：1", 0.040)
		SetTextTagPos(showTxt, GetLocationX(showLoc) - 150, GetLocationY(showLoc), 0)
		SetTextTagColor(showTxt, color[1], color[2], color[3], PercentTo255(100))
		SetTextTagPermanent( showTxt, true )
		overdraft_showTxt[playerID + 1] = showTxt
		return
	end
	color[1] = color[1] + 20
	color[2] = color[2] - 20
	color[3] = color[3] - 15
	if(255 < color[1]) then
		color[1] = 255
	end
	if(0 > color[2]) then
		color[2] = 0
	end
	if(0 > color[3]) then
		color[3] = 0
	end
	showTxt = overdraft_showTxt[playerID + 1]
	local count = overdraft_count[playerID + 1]
	SetTextTagText(showTxt, "透支点：" .. count, 0.040)
	SetTextTagColor(showTxt, color[1], color[2], color[3], PercentTo255(100))
	--团队模式没有孤狼，个人模式8点孤狼 
	--[[ if(8 == count and 1 == GAME_ENDLESS_TYPE) then
		PlayerSetOneFight(playerID)
		DisplayTextToPlayer(Player(playerID), 0, 0, "|cFFF00000您的透支点数已经超过8点，现在开启孤狼模式！|r")
		for i, v in pairs(Player_Index_Arr) do
			if(v ~= playerID) then
				SetPlayerAlliance( Player(v), Player(playerID), ALLIANCE_SHARED_CONTROL, false )
				DisplayTextToPlayer(Player(i), 0, 0, "|cffffcc00玩家|r" .. GetPlayerNameStr(Player(playerID)) .. "|cffffcc00的透支点数已经超过8点，该玩家开启孤狼模式！|r")
			end
		end
	end ]]
end

local function OverdraftHide(playerID)
	if(nil == overdraft_showTxt[playerID + 1]) then
		return
	end
	local showTxt = overdraft_showTxt[playerID + 1]
	DestroyTextTag( showTxt )
	overdraft_showTxt[playerID + 1] = nil
end

function OverdraftHideAll()
	local unit
	for i = 0, 3, 1 do
		OverdraftHide(i)
		unit = Player_Build_Unit[i + 1]
		if(nil ~= unit and 0 < GetUnitAbilityLevel(unit, GetId('J102'))) then
			UnitRemoveAbility(unit, GetId('J102'))
			UnitAddAbility(unit, GetId('T062'))
		end
	end
end
