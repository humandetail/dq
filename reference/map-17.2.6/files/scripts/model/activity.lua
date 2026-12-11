
local Activity_TimerDialog
local Activity_Dur_Time = 60
Activity_mon_Arr = {}
local Activity_mon_damage_trig_arr = {}

local Activity_mon_Path = {4, 6, 23, 21}
local openNum = 1
local japi = require "jass.japi"



local function Activity_End()
    local timer = GetExpiredTimer()
    DestroyTimer(timer)

    --福利结算
    local damage
    local player
    local playerDamageArr = {}
    local obj = {}
    for i,v in pairs(Activity_Damage_Sum) do
        damage = Activity_Damage_Sum[i]
        if(0 < damage) then
            playerDamageArr[#playerDamageArr + 1] = {i, damage}
        end
        Activity_Damage_Sum[i] = 0
    end
    local act_score = 300 + (GetArrRealLen(Player_Index_Arr) - 1) * 100
    table.sort( playerDamageArr, function(a,b) return a[2] > b[2] end )
    if(0 < GetArrRealLen(playerDamageArr)) then
        DisplayTextToAll("|cffffcc00结算奖励：|r", 10)
    end
    for i,v in pairs(playerDamageArr) do
        obj = playerDamageArr[i]
        player = Player(obj[1] - 1)
        if(1000 > obj[2]) then
            act_score = 100
        end
        DZAPI_ACT_SCORE_SET(player, act_score)
        DisplayTextToAll("|cffffcc00NO." .. i .. "、|r" .. GetPlayerNameStr(player) .. "|cffffcc00：" .. "伤害|r[|cffCD2626" .. math.floor(obj[2]) .. "|r]" .. "|cffffcc00新年活动积分奖励点数：|r[|cffEE7621" .. act_score .. "|r]", 10)
        if(100 >= act_score) then
            act_score = 100
        else
            act_score = act_score - 100
        end
    end
    Activity_Damage_Sum = {0, 0, 0, 0}

    for i,v in pairs(Activity_mon_Arr) do
        RemoveUnit(v)
    end
    for i,v in pairs(Activity_mon_damage_trig_arr) do
        DestroyTrigger(v)
    end
    Activity_mon_Arr = {}
    Activity_mon_damage_trig_arr = {}
    if(nil ~= Activity_TimerDialog) then
        DestroyTimerDialog(Activity_TimerDialog)
        Activity_TimerDialog = nil
    end
end

local function Activity_CreateDamageTrig( unit )
    local trig = CreateTrigger()
    TriggerRegisterUnitEvent(trig, unit, EVENT_UNIT_DAMAGED)
    TriggerAddAction(trig, anyUnitDamaged)

    local i = 1
    while(nil ~= Activity_mon_Arr[i])
    do
        i = i + 1
    end
    Activity_mon_Arr[i] = unit
    Activity_mon_damage_trig_arr[i] = trig
    trig = nil
end

function Activity_Open()
    if(0 < openNum or 30 > cur_monLv or 0 ~= Game_Mode) then
        return
    end
    DisplayTextToAll("|cff5CACEE新年彩蛋触发：圣诞老人驾驶麋鹿车出现在外圈，快去攻击他，获取新年活动积分！|r", 10)
    openNum = openNum + 1
    local randomIndex = GetRandomInt(1, 4)
    local locA = GetRectCenter(pos_arr_monster_path[Activity_mon_Path[randomIndex]])
    PingMinimap( GetLocationX(locA), GetLocationY(locA), 2 )
    local monster = CreateUnitAtLoc(Player(11), GetId('m401'), locA, 0)
    RemoveGuardPosition(monster)
    SetUnitUserData(monster, tonumber(Activity_mon_Path[randomIndex] .. "50" .. randomIndex))
    local monTimer = CreateTimer()
    TimerStart(monTimer, Activity_Dur_Time, false, Activity_End)
    if(nil ~= Activity_TimerDialog) then
        DestroyTimerDialog(Activity_TimerDialog)
        Activity_TimerDialog = nil
    end
    Activity_TimerDialog = CreateTimerDialog(monTimer)
    local contentStr = "距离圣诞老人到达目的地还剩"
    TimerDialogSetTitle(Activity_TimerDialog, contentStr)
    TimerDialogDisplay(Activity_TimerDialog, true)
    Activity_CreateDamageTrig(monster)
    randomIndex = randomIndex + 1
    if(4 < randomIndex) then
        randomIndex = randomIndex - 4
    end
    local locB = GetRectCenter(pos_arr_monster_path[Activity_mon_Path[randomIndex]])
    IssuePointOrderLoc(monster, "move", locB)
end

function Activity_Monster_Run(unit)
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
    local index = IsInTable(i, Activity_mon_Path)
    if(-1 == index) then
        return
    end
    index = index + 1
    if(4 < index) then
        index = index - 4
    end
    
    --DisplayTextToAll(index .. "||" .. i, 10)
    SetUnitUserData(unit, tonumber(i .. "50" .. Activity_mon_Path[index]))
    IssuePointOrderLoc(unit, "move", GetRectCenter(pos_arr_monster_path[Activity_mon_Path[index]]))
end

function Activity_Damage_Event(attacker, defUnit)
    local damage = japi.GetEventDamage(0)
    japi.EXSetEventDamage(0)
    if(nil == attacker or false == UnitIsPlayer(attacker)) then
        return
    end
    local player = GetOwningPlayer(attacker)
    local index = GetPlayerId(player) + 1
    Activity_Damage_Sum[index] = Activity_Damage_Sum[index] + damage
end