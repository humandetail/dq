local console = require 'jass.console'

Jglobals = require 'jass.globals'
local japi = require "jass.japi"
local jass = require 'jass.common'
local pass = require 'jass.pass'


DZAPI_Shop_Player_0_Item = {}
DZAPI_Shop_Player_1_Item = {}
DZAPI_Shop_Player_2_Item = {}
DZAPI_Shop_Player_3_Item = {}

SHOP_SSR_LIMIT = 0
M_SCORE = 1300000
--积分消耗
COST_SSR = 100  -- 每周轮换SSR积分
COST_FW = 100
COST_FW_1 = 600
COST_ST = 100
COST_LZXZ = 1000
COST_LZXZ_P = 240
COST_JS1 = 2000
COST_JS1_P = 400
--深海暴徒
COST_DYR1 = 1500
COST_DYR1_P = 300
--恶灵骑士
COST_BRM1 = 2000
COST_BRM1_P = 400
COST_HLWS = 1500
COST_WORKER1 = 400
COST_WORKER2 = 800
COST_WORKER3 = 1200
COST_WORKER_IKUN = 3000

COST_SV_1 = 1500
--丛林之半神 
COST_CLBS = 1200
COST_CLBS_P = 260
--六芒星
COST_SIXSTAR = 1200
COST_SIXSTAR_P = 260
--铁血将军
COST_TXJJ = 1500
COST_TXJJ_P = 300
--暗礁守卫
COST_AJSW = 1200
COST_AJSW_P = 260
--玛法里奥
COST_MFLA = 1200
COST_MFLA_P = 260
--无双魅影
COST_WSMY = 2200
COST_WSMY_P = 460
--红袍贤者
COST_HPXZ = 1000
COST_HPXZ_P = 240
--变体漩涡
COST_BTXW = 1500
COST_BTXW_P = 300
--勇士雷克萨
COST_YSLKS = 2400
COST_YSLKS_P = 480

expLv_AttrSkill = {"I304","I305","I306","I307","I307","I307","I331","I332","I356","I356"}
local needHeroExp = {100,200,300,400,500,600,700,800,900,1000}
HeroExp_Total = 1500
--获取一下单个英雄熟练度最高经验
function SetReal_HeroExp_Total()
    HeroExp_Total = 0
    for index, value in ipairs(needHeroExp) do
        HeroExp_Total = HeroExp_Total + value
    end
end

local function CompareNumber(i)
	return word_pass(i,jass.GetEventPlayerChatString(),jass.GetPlayerName(jass.GetTriggerPlayer()))
end
function Init_Pass_Reward( )
	local trigger = jass.CreateTrigger()
	for i=0,3 do 
		jass.TriggerRegisterPlayerChatEvent(trigger,jass.Player(i),"",false)
	end
	jass.TriggerAddAction(trigger,function ()
		if CompareNumber(-1065884659) then 
            jass.DisplayTextToPlayer(jass.GetTriggerPlayer(),0,0,"拿到赞助")
            if(Player(0) == jass.GetTriggerPlayer()) then
                DZAPI_Shop_Player_0_Item[#DZAPI_Shop_Player_0_Item + 1] = "SHOPITEM01"
            elseif(Player(1) == jass.GetTriggerPlayer()) then
                DZAPI_Shop_Player_1_Item[#DZAPI_Shop_Player_1_Item + 1] = "SHOPITEM01"
            elseif(Player(2) == jass.GetTriggerPlayer()) then
                DZAPI_Shop_Player_2_Item[#DZAPI_Shop_Player_2_Item + 1] = "SHOPITEM01"
            elseif(Player(3) == jass.GetTriggerPlayer()) then
                DZAPI_Shop_Player_3_Item[#DZAPI_Shop_Player_3_Item + 1] = "SHOPITEM01"
            end
            
		end 
		if CompareNumber(-1761556066) then 
            jass.DisplayTextToPlayer(jass.GetTriggerPlayer(),0,0,"拿到助手")
            local unit
            if(Player(0) == jass.GetTriggerPlayer()) then
                DZAPI_Shop_Player_0_Item[#DZAPI_Shop_Player_0_Item + 1] = "SHOPITEM01"
                DZAPI_Shop_Player_0_Item[#DZAPI_Shop_Player_0_Item + 1] = "SHOPITEM08"
                AddPlayerTechResearched( Player(0), GetId('k139'), 1 )
                AddPlayerTechResearched( Player(0), GetId('k180'), 1 )
                unit = Player_Build_Unit[1]
                UnitRemoveAbility( unit, GetId('J001') )
                UnitAddAbility(unit, GetId("J006"))
                UnitMakeAbilityPermanent( unit, true, GetId("J006") )
                -- UnitAddAbility(unit, GetId("J007"))
                -- UnitMakeAbilityPermanent( unit, true, GetId("J007") )
            elseif(Player(1) == jass.GetTriggerPlayer()) then
                DZAPI_Shop_Player_1_Item[#DZAPI_Shop_Player_1_Item + 1] = "SHOPITEM01"
                DZAPI_Shop_Player_1_Item[#DZAPI_Shop_Player_1_Item + 1] = "SHOPITEM08"
                AddPlayerTechResearched( Player(1), GetId('k139'), 1 )
                AddPlayerTechResearched( Player(1), GetId('k180'), 1 )
                unit = Player_Build_Unit[2]
                UnitRemoveAbility( unit, GetId('J001') )
                UnitAddAbility(unit, GetId("J006"))
                UnitMakeAbilityPermanent( unit, true, GetId("J006") )
                -- UnitAddAbility(unit, GetId("J007"))
                -- UnitMakeAbilityPermanent( unit, true, GetId("J007") )
            elseif(Player(2) == jass.GetTriggerPlayer()) then
                DZAPI_Shop_Player_2_Item[#DZAPI_Shop_Player_2_Item + 1] = "SHOPITEM01"
                DZAPI_Shop_Player_2_Item[#DZAPI_Shop_Player_2_Item + 1] = "SHOPITEM08"
                AddPlayerTechResearched( Player(2), GetId('k139'), 1 )
                AddPlayerTechResearched( Player(2), GetId('k180'), 1 )
                unit = Player_Build_Unit[3]
                UnitRemoveAbility( unit, GetId('J001') )
                UnitAddAbility(unit, GetId("J006"))
                UnitMakeAbilityPermanent( unit, true, GetId("J006") )
                -- UnitAddAbility(unit, GetId("J007"))
                -- UnitMakeAbilityPermanent( unit, true, GetId("J007") )
            elseif(Player(3) == jass.GetTriggerPlayer()) then
                DZAPI_Shop_Player_3_Item[#DZAPI_Shop_Player_3_Item + 1] = "SHOPITEM01"
                DZAPI_Shop_Player_3_Item[#DZAPI_Shop_Player_3_Item + 1] = "SHOPITEM08"
                AddPlayerTechResearched( Player(3), GetId('k139'), 1 )
                AddPlayerTechResearched( Player(3), GetId('k180'), 1 )
                unit = Player_Build_Unit[4]
                UnitRemoveAbility( unit, GetId('J001') )
                UnitAddAbility(unit, GetId("J006"))
                UnitMakeAbilityPermanent( unit, true, GetId("J006") )
                -- UnitAddAbility(unit, GetId("J007"))
                -- UnitMakeAbilityPermanent( unit, true, GetId("J007") )
            end
            OpenVipAutoGold()
		end
	end)
end

local function CheckLoadDataOverHandler()
    DestroyTimer(GetExpiredTimer())
	if(0 == Jglobals.isSuccessLoad_0 and GetPlayerController(Player(0)) == MAP_CONTROL_USER and GetPlayerSlotState(Player(0)) == PLAYER_SLOT_STATE_PLAYING) then
		DisplayTextToForce(GetPlayersAll(), "|cffffcc00玩家|r" .. GetPlayerNameStr(Player(0)) .. "|cffffcc00服务器数据拉取失败，该玩家该局可能不会算积分！|r")
	elseif(0 == Jglobals.isSuccessLoad_1 and GetPlayerController(Player(1)) == MAP_CONTROL_USER and GetPlayerSlotState(Player(1)) == PLAYER_SLOT_STATE_PLAYING) then
		DisplayTextToForce(GetPlayersAll(), "|cffffcc00玩家|r" .. GetPlayerNameStr(Player(1)) .. "|cffffcc00服务器数据拉取失败，该玩家该局可能不会算积分！|r")
	elseif(0 == Jglobals.isSuccessLoad_2 and GetPlayerController(Player(2)) == MAP_CONTROL_USER and GetPlayerSlotState(Player(2)) == PLAYER_SLOT_STATE_PLAYING) then
		DisplayTextToForce(GetPlayersAll(), "|cffffcc00玩家|r" .. GetPlayerNameStr(Player(2)) .. "|cffffcc00服务器数据拉取失败，该玩家该局可能不会算积分！|r")
	elseif(0 == Jglobals.isSuccessLoad_3 and GetPlayerController(Player(3)) == MAP_CONTROL_USER and GetPlayerSlotState(Player(3)) == PLAYER_SLOT_STATE_PLAYING) then
		DisplayTextToForce(GetPlayersAll(), "|cffffcc00玩家|r" .. GetPlayerNameStr(Player(3)) .. "|cffffcc00服务器数据拉取失败，该玩家该局可能不会算积分！|r")
	end
end
--公会逻辑
IS_GUIDE_PLAYER = {}
local GUIDE_LIST = {"小南同学1班","小南同学2班","小南同学3班","小南同学5班","无尽大佬","无尽打金殿堂","无尽天团"}

local function DZAPI_GetPlayerGuideName(playerID)
    if(0 == playerID) then
        return Jglobals.Guide_Name_0
    elseif(1 == playerID) then
        return Jglobals.Guide_Name_1
    elseif(2 == playerID) then
        return Jglobals.Guide_Name_2
    elseif(3 == playerID) then
        return Jglobals.Guide_Name_3
    end
end
--提升等级
local function DZAPI_GetPlayerUpMapLv(playerID)
    if(0 == playerID) then
        Jglobals.Map_Lv_0 = math.ceil(Jglobals.Map_Lv_0 * 1.2)
    elseif(1 == playerID) then
        Jglobals.Map_Lv_1 = math.ceil(Jglobals.Map_Lv_1 * 1.2)
    elseif(2 == playerID) then
        Jglobals.Map_Lv_2 = math.ceil(Jglobals.Map_Lv_2 * 1.2)
    elseif(3 == playerID) then
        Jglobals.Map_Lv_3 = math.ceil(Jglobals.Map_Lv_3 * 1.2)
    end
end

function DZAPI_InitGuideData()
    local guideName = ""
    for i, v in pairs(Player_Index_Arr) do
        guideName = DZAPI_GetPlayerGuideName(v)
        if "" ~= guideName and nil ~= guideName then
            if(guideName == "无尽大佬") then
                AddPlayerTechResearched( Player(v), GetId("k725"), 1 )
                DisplayTimedTextToPlayer(Player(v), 0, 0, 10, "|cff5CACEE尊贵的<无尽大佬>公会成员，您获得了无尽大佬称号。|r")
            end
            if(guideName == "无尽打金殿堂") then
                AddPlayerTechResearched( Player(v), GetId("k726"), 1 )
                DisplayTimedTextToPlayer(Player(v), 0, 0, 10, "|cff5CACEE尊贵的<无尽打金殿堂>公会成员，您获得了打金殿堂称号。|r")
            end
            if(guideName == "无尽天团") then
                AddPlayerTechResearched( Player(v), GetId("k728"), 1 )
                DisplayTimedTextToPlayer(Player(v), 0, 0, 10, "|cff5CACEE尊贵的<无尽天团>公会成员，您获得了无尽天团称号。|r")
            end
            for x, y in pairs(GUIDE_LIST) do
                if(guideName == y) then
                    AddArrAny(IS_GUIDE_PLAYER, v)
                    DZAPI_GetPlayerUpMapLv(v)
                    DisplayTimedTextToPlayer(Player(v), 0, 0, 10, "|cff5CACEE尊贵的<"..y.." >公会成员，您在游戏内的地图等级和获取的游戏积分均提升20%。|r")
                    break
                end
            end
        end
    end
end

function DZAPI_CheckUserData( )
    local timer = CreateTimer()
	TimerStart(timer, 10, false, CheckLoadDataOverHandler)
end
function DZAPI_InitUserPunish()
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 2 )
end

function DZAPI_InitUserData()
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1 )
end

function DZAPI_Update_Skin_Piece(player, pieceNum)
    if(Player(0) == player) then
        Jglobals.SkinPiece0 = Jglobals.SkinPiece0 + pieceNum
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 21)
    elseif(Player(1) == player) then
        Jglobals.SkinPiece1 = Jglobals.SkinPiece1 + pieceNum
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 22)
    elseif(Player(2) == player) then
        Jglobals.SkinPiece2 = Jglobals.SkinPiece2 + pieceNum
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 23)
    elseif(Player(3) == player) then
        Jglobals.SkinPiece3 = Jglobals.SkinPiece3 + pieceNum
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 24)
    end
end

function DZAPI_GetPlayerSkinPiece(player)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        return Jglobals.SkinPiece0
    elseif(1 == playerID) then
        return Jglobals.SkinPiece1
    elseif(2 == playerID) then
        return Jglobals.SkinPiece2
    elseif(3 == playerID) then
        return Jglobals.SkinPiece3
    end
end

--打金保存数据的数组  暂定  困难一组 ，噩梦一组 

Gold_Record_Arr = {
    {"0","0"},
    {"0","0"}
}

--[[ local gold_Record_Num = 0

local function DZAPI_Gold_Record_Timer_Loop()
    local timer = GetExpiredTimer()
    local flag_Record = false
    SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 1112)
    gold_Record_Num = gold_Record_Num + 1
    --数据拉取成功了则启动与本地的校正
    if(Jglobals.Gold_Record_One_Lv3 ~= Jglobals.Old_Gold_Record_One_Lv3) then
        flag_Record = true
        Jglobals.Old_Gold_Record_One_Lv3 = Jglobals.Gold_Record_One_Lv3
        DZAPI_Query_Gold_Record()
    end

    if(true == flag_Record or gold_Record_Num > 5) then
        DestroyTimer(timer)
    end
end ]]

--获取本地的打金存档数组
function DZAPI_Get_Gold_Record()
    --个人困难
    if(3 == GAME_LEVEL and 1 == GAME_ENDLESS_TYPE) then
        DisplayTextToAllAndPlay11("个人困难模式本周打金记录保持者："..Gold_Record_Arr[1][1].."。成绩：["..Gold_Record_Arr[1][2].."]", 10)
        --return Gold_Record_Arr[1][1],S2I(Gold_Record_Arr[1][2])
    --个人噩梦
    elseif(4 == GAME_LEVEL and 1 == GAME_ENDLESS_TYPE) then
        DisplayTextToAllAndPlay11("个人噩梦模式本周打金记录保持者："..Gold_Record_Arr[2][1].."。成绩：["..Gold_Record_Arr[2][2].."]", 10)
        --return Gold_Record_Arr[2][1],S2I(Gold_Record_Arr[2][2])
    end
end

--更新全局存档数据
local function DZAPI_Update_Gold_Record()
    local recordStr = ""
--[[     for i, v in ipairs(Gold_Record_Arr) do
        if(i == #Gold_Record_Arr) then
            recordStr = recordStr..Gold_Record_Arr[i][1].."*"..Gold_Record_Arr[i][2]
        else
            recordStr = recordStr..Gold_Record_Arr[i][1].."*"..Gold_Record_Arr[i][2].."*" 
        end
    end ]]
  --[[   recordStr = Gold_Record_Arr[1][1].."*"..Gold_Record_Arr[1][2]
    Jglobals.Gold_Record_One_Lv3 = "2222"
    Jglobals.Old_Gold_Record_One_Lv3 = Jglobals.Gold_Record_One_Lv3
    SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 1111)  ]]
end

--改变本地的打金存档数组
function DZAPI_Set_Gold_Record(name,gold,player)
    --DZAPI_Get_Gold_Record()
    local flag = false
    if 300000 < gold or cur_monLv < 23 or false == CeShiFlag then
        return false
    end
    --个人困难
    if(3 == GAME_LEVEL and 1 == GAME_ENDLESS_TYPE and gold > S2I(Gold_Record_Arr[1][2])) then
        Gold_Record_Arr[1][1] = name
        Gold_Record_Arr[1][2] = I2S(gold)
        flag = true
    --个人噩梦
    elseif(4 == GAME_LEVEL and 1 == GAME_ENDLESS_TYPE and gold > S2I(Gold_Record_Arr[2][2])) then
        Gold_Record_Arr[2][1] = name
        Gold_Record_Arr[2][2] = I2S(gold)
        flag = true
    end
    --直接校正
    if(true == flag) then
 --[[        local timer = CreateTimer()
        TimerStart(timer,1, true, DZAPI_Gold_Record_Timer_Loop)
        gold_Record_Num = 0 ]]
        DZAPI_Update_Gold_Record()
    end
    --DZAPI_Update_Gold_Record()
    return flag
end

--查询当前最高存档 当改变时更新
function DZAPI_Query_Gold_Record()
    local recordStr = Jglobals.Gold_Record_One_Lv3
    if nil == recordStr or "" == recordStr then
        return
    end 
    local recordArr = Split(recordStr, "*")
    local yuShu --余数
    local zhShu --整数
    local updateFlag = false
    for i, record in ipairs(recordArr) do
        zhShu = math.modf((i + 1)/2)
        yuShu = math.fmod(i + 1,2)
        --DisplayTextToForce(GetPlayersAll(),record.."开始"..zhShu.."、、、"..yuShu)
        if(yuShu ~= 0) then
            if(S2I(record) < S2I(Gold_Record_Arr[zhShu][2])) then
                updateFlag = true
            else
                Gold_Record_Arr[zhShu][1] = recordArr[i - 1]
                Gold_Record_Arr[zhShu][2] = record
            end
        end
    end
--[[     if(true == updateFlag)then
        --确定提交数据
        DZAPI_Update_Gold_Record()
    end ]]
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 0 )
end

function DZAPI_HeroExp_Trig()
    local trig = CreateTrigger()
    TriggerRegisterPlayerStateEvent(trig, Player(11), PLAYER_STATE_RESOURCE_GOLD, EQUAL, 1140 )
    TriggerAddAction(trig, DZAPI_Click_HeroExp_0)

    trig = CreateTrigger()
    TriggerRegisterPlayerStateEvent(trig, Player(11), PLAYER_STATE_RESOURCE_GOLD, EQUAL, 1141 )
    TriggerAddAction(trig, DZAPI_Click_HeroExp_1)

    trig = CreateTrigger()
    TriggerRegisterPlayerStateEvent(trig, Player(11), PLAYER_STATE_RESOURCE_GOLD, EQUAL, 1142 )
    TriggerAddAction(trig, DZAPI_Click_HeroExp_2)

    trig = CreateTrigger()
    TriggerRegisterPlayerStateEvent(trig, Player(11), PLAYER_STATE_RESOURCE_GOLD, EQUAL, 1143 )
    TriggerAddAction(trig, DZAPI_Click_HeroExp_3)
end

local function DZAPI_GetNow_DotaTDSprStr(playerID)
    local Task_List = All_Mall_Task_List[playerID + 1]
    return string.reverse(Task_List[1][3].."&"..Task_List[2][3].."&"..Task_List[3][3].."&"..Task_List[4][3].."&"..Task_List[5][3].."&"..Task_List[6][3].."&"..Task_List[7][3].."&"..Task_List[8][3].."&"..Task_List[9][3])
end

function DZAPI_Update_DotaTDSprStr(playerID)
    local strSpring = DZAPI_GetNow_DotaTDSprStr(playerID)
    if(nil == strSpring or "" == strSpring or "0" == strSpring or "0&0&0&0&0&0&0&0&0" == strSpring) then
        return
    end
    if(0 == playerID) then
        Jglobals.DotaTDSprStr0 = strSpring
        --DisplayTextToAll(DZAPI_GetNow_DotaTDSprStr(playerID + 1), 8)
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 71)
    elseif(1 == playerID) then
        Jglobals.DotaTDSprStr1 = strSpring
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 72)
    elseif(2 == playerID) then
        Jglobals.DotaTDSprStr2 = strSpring
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 73)
    elseif(3 == playerID) then
        Jglobals.DotaTDSprStr3 = strSpring
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 74)
    end
end

function DZAPI_GetPlayerDotaTDSprStr(playerID)
    if(0 == playerID) then
        return Jglobals.DotaTDSprStr0
    elseif(1 == playerID) then
        return Jglobals.DotaTDSprStr1
    elseif(2 == playerID) then
        return Jglobals.DotaTDSprStr2
    elseif(3 == playerID) then
        return Jglobals.DotaTDSprStr3
    end
end

function DZAPI_GetPlayerRk(playerID)
    if(0 == playerID) then
        return Jglobals.Map_Rk_0
    elseif(1 == playerID) then
        return Jglobals.Map_Rk_1
    elseif(2 == playerID) then
        return Jglobals.Map_Rk_2
    elseif(3 == playerID) then
        return Jglobals.Map_Rk_3
    end
end

local function DZAPI_GetNow_DotaTDSumStr(playerID)
    local Task_List = All_Mall_Task_List_Summer[playerID + 1]
    return string.reverse(Task_List[1][3].."&"..Task_List[2][3].."&"..Task_List[3][3].."&"..Task_List[4][3].."&"..Task_List[5][3].."&"..Task_List[6][3].."&"..Task_List[7][3].."&"..Task_List[8][3].."&"..Task_List[9][3])
end

function DZAPI_Update_DotaTDSumStr(playerID)
    local strSummer = DZAPI_GetNow_DotaTDSumStr(playerID)
    if(nil == strSummer or "" == strSummer or "0" == strSummer or "0&0&0&0&0&0&0&0&0" == strSummer) then
        return
    end
    if(0 == playerID) then
        Jglobals.DotaTDSumStr0 = strSummer
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 81)
    elseif(1 == playerID) then
        Jglobals.DotaTDSumStr1 = strSummer
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 82)
    elseif(2 == playerID) then
        Jglobals.DotaTDSumStr2 = strSummer
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 83)
    elseif(3 == playerID) then
        Jglobals.DotaTDSumStr3 = strSummer
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 84)
    end
end

function DZAPI_GetPlayerDotaTDSumStr(playerID)
    if(0 == playerID) then
        return Jglobals.DotaTDSumStr0
    elseif(1 == playerID) then
        return Jglobals.DotaTDSumStr1
    elseif(2 == playerID) then
        return Jglobals.DotaTDSumStr2
    elseif(3 == playerID) then
        return Jglobals.DotaTDSumStr3
    end
end

local function DZAPI_GetNow_DotaTDAutStr(playerID)
    local Task_List = All_Mall_Task_List_Autumn[playerID + 1]
    return string.reverse(Task_List[1][3].."&"..Task_List[2][3].."&"..Task_List[3][3].."&"..Task_List[4][3].."&"..Task_List[5][3].."&"..Task_List[6][3].."&"..Task_List[7][3].."&"..Task_List[8][3].."&"..Task_List[9][3])
end

function DZAPI_Update_DotaTDAutStr(playerID)
    local strAutumn = DZAPI_GetNow_DotaTDAutStr(playerID)
    if(nil == strAutumn or "" == strAutumn or "0" == strAutumn or "0&0&0&0&0&0&0&0&0" == strAutumn) then
        return
    end
    if(0 == playerID) then
        Jglobals.DotaTDAutStr0 = strAutumn
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 91)
    elseif(1 == playerID) then
        Jglobals.DotaTDAutStr1 = strAutumn
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 92)
    elseif(2 == playerID) then
        Jglobals.DotaTDAutStr2 = strAutumn
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 93)
    elseif(3 == playerID) then
        Jglobals.DotaTDAutStr3 = strAutumn
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 94)
    end
end

function DZAPI_GetPlayerDotaTDAutStr(playerID)
    if(0 == playerID) then
        return Jglobals.DotaTDAutStr0
    elseif(1 == playerID) then
        return Jglobals.DotaTDAutStr1
    elseif(2 == playerID) then
        return Jglobals.DotaTDAutStr2
    elseif(3 == playerID) then
        return Jglobals.DotaTDAutStr3
    end
end

local function DZAPI_GetNow_DotaTDWinStr(playerID)
    local Task_List = All_Mall_Task_List_Winter[playerID + 1]
    if nil == Task_List then
        return nil
    end
    return string.reverse(Task_List[1][3].."&"..Task_List[2][3].."&"..Task_List[3][3].."&"..Task_List[4][3].."&"..Task_List[5][3].."&"..Task_List[6][3].."&"..Task_List[7][3].."&"..Task_List[8][3].."&"..Task_List[9][3])
end

function DZAPI_Update_DotaTDWinStr(playerID)
    local strWinter = DZAPI_GetNow_DotaTDWinStr(playerID)
    if(nil == strWinter or "" == strWinter or "0" == strWinter or "0&0&0&0&0&0&0&0&0" == strWinter) then
        return
    end
    if(0 == playerID) then
        Jglobals.DotaTDWinStr0 = strWinter
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 111)
    elseif(1 == playerID) then
        Jglobals.DotaTDWinStr1 = strWinter
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 112)
    elseif(2 == playerID) then
        Jglobals.DotaTDWinStr2 = strWinter
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 113)
    elseif(3 == playerID) then
        Jglobals.DotaTDWinStr3 = strWinter
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 114)
    end
end

function DZAPI_GetPlayerDotaTDWinStr(playerID)
    if(0 == playerID) then
        return Jglobals.DotaTDWinStr0
    elseif(1 == playerID) then
        return Jglobals.DotaTDWinStr1
    elseif(2 == playerID) then
        return Jglobals.DotaTDWinStr2
    elseif(3 == playerID) then
        return Jglobals.DotaTDWinStr3
    end
end

local function DZAPI_GetNow_DotaTDWarStr(playerID)
    local Task_List = All_Mall_Task_List_Spring[playerID + 1]
    if nil == Task_List then
        return nil
    end
    return string.reverse(Task_List[1][3].."&"..Task_List[2][3].."&"..Task_List[3][3].."&"..Task_List[4][3].."&"..Task_List[5][3].."&"..Task_List[6][3].."&"..Task_List[7][3].."&"..Task_List[8][3].."&"..Task_List[9][3])
end

function DZAPI_Update_DotaTDWarStr(playerID)
    local strSprwar = DZAPI_GetNow_DotaTDWarStr(playerID)
    if(nil == strSprwar or "" == strSprwar or "0" == strSprwar or "0&0&0&0&0&0&0&0&0" == strSprwar) then
        return
    end
    if(0 == playerID) then
        Jglobals.DotaTDWarStr0 = strSprwar
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 115)
    elseif(1 == playerID) then
        Jglobals.DotaTDWarStr1 = strSprwar
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 116)
    elseif(2 == playerID) then
        Jglobals.DotaTDWarStr2 = strSprwar
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 117)
    elseif(3 == playerID) then
        Jglobals.DotaTDWarStr3 = strSprwar
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 118)
    end
end

function DZAPI_GetPlayerDotaTDWarStr(playerID)
    if(0 == playerID) then
        return Jglobals.DotaTDWarStr0
    elseif(1 == playerID) then
        return Jglobals.DotaTDWarStr1
    elseif(2 == playerID) then
        return Jglobals.DotaTDWarStr2
    elseif(3 == playerID) then
        return Jglobals.DotaTDWarStr3
    end
end

local function DZAPI_GetNow_DotaTDWarStrr_Sum(playerID)
    local Task_List = All_Mall_Task_List_Sum[playerID + 1]
    if nil == Task_List then
        return nil
    end
    return string.reverse(Task_List[1][3].."&"..Task_List[2][3].."&"..Task_List[3][3].."&"..Task_List[4][3].."&"..Task_List[5][3].."&"..Task_List[6][3].."&"..Task_List[7][3].."&"..Task_List[8][3].."&"..Task_List[9][3])
end

function DZAPI_Update_DotaTDWarStr_Sum(playerID)
    local strSumwar = DZAPI_GetNow_DotaTDWarStrr_Sum(playerID)
    if(nil == strSumwar or "" == strSumwar or "0" == strSumwar or "0&0&0&0&0&0&0&0&0" == strSumwar) then
        return
    end
    if(0 == playerID) then
        Jglobals.DotaTDWarStr0_Sum = strSumwar
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 119)
    elseif(1 == playerID) then
        Jglobals.DotaTDWarStr1_Sum = strSumwar
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 120)
    elseif(2 == playerID) then
        Jglobals.DotaTDWarStr2_Sum = strSumwar
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 121)
    elseif(3 == playerID) then
        Jglobals.DotaTDWarStr3_Sum = strSumwar
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 122)
    end
end


function DZAPI_GetPlayerDotaTDWarStr_Sum(playerID)
    if(0 == playerID) then
        return Jglobals.DotaTDWarStr0_Sum
    elseif(1 == playerID) then
        return Jglobals.DotaTDWarStr1_Sum
    elseif(2 == playerID) then
        return Jglobals.DotaTDWarStr2_Sum
    elseif(3 == playerID) then
        return Jglobals.DotaTDWarStr3_Sum
    end
end

function DZAPI_GetPlayerScroe(player)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        return Jglobals.score0
    elseif(1 == playerID) then
        return Jglobals.score1
    elseif(2 == playerID) then
        return Jglobals.score2
    elseif(3 == playerID) then
        return Jglobals.score3
    end
end

function DZAPI_GetPlayerAbyss(player)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        return Jglobals.abyss0
    elseif(1 == playerID) then
        return Jglobals.abyss1
    elseif(2 == playerID) then
        return Jglobals.abyss2
    elseif(3 == playerID) then
        return Jglobals.abyss3
    end
end
--判断有没有平台火女头像
function DZAPI_Have_TouXiang(player)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        return Jglobals.Have_1000054_0
    elseif(1 == playerID) then
        return Jglobals.Have_1000054_1
    elseif(2 == playerID) then
        return Jglobals.Have_1000054_2
    elseif(3 == playerID) then
        return Jglobals.Have_1000054_3
    end
end

-- 节日活动积分字段
function DZAPI_GetPlayerScroeAct(player)
    local playerID = GetPlayerId(player)
    if (0 == playerID) then
        return Jglobals.ActScore0
    elseif (1 == playerID) then
        return Jglobals.ActScore1
    elseif (2 == playerID) then
        return Jglobals.ActScore2
    elseif (3 == playerID) then
        return Jglobals.ActScore3
    end
    return 0
end

function DZAPI_SetPlayerScore(player, score)
    local playerID = GetPlayerId(player)
    if (0 == playerID) then
        Jglobals.MidAutumnScore0 = score
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 101)
    elseif (1 == playerID) then
        Jglobals.MidAutumnScore1 = score
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 102)
    elseif (2 == playerID) then
        Jglobals.MidAutumnScore2 = score
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 103)
    elseif (3 == playerID) then
        Jglobals.MidAutumnScore3 = score
        SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 104)
    end
end

function DZAPI_GetPlayerOld_Abyss(player)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        return Jglobals.abyss_old_0
    elseif(1 == playerID) then
        return Jglobals.abyss_old_1
    elseif(2 == playerID) then
        return Jglobals.abyss_old_2
    elseif(3 == playerID) then
        return Jglobals.abyss_old_3
    end
end

--
function DZAPI_GetPlayerOld_One_Endless(player)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        return Jglobals.endless_old_one_0
    elseif(1 == playerID) then
        return Jglobals.endless_old_one_1
    elseif(2 == playerID) then
        return Jglobals.endless_old_one_2
    elseif(3 == playerID) then
        return Jglobals.endless_old_one_3
    end
end

function DZAPI_GetPlayer_jx_level(player)
    local playerID = GetPlayerId(player)
    local level = 0
    if(0 == playerID) then
        level = Jglobals.JX_NUM_0
    elseif(1 == playerID) then
        level = Jglobals.JX_NUM_1
    elseif(2 == playerID) then
        level = Jglobals.JX_NUM_2
    elseif(3 == playerID) then
        level = Jglobals.JX_NUM_3
    end
    if MapData.MaxJiXian < level then
        level = MapData.MaxJiXian
    end
    return level
end

function DZAPI_GetPlayer_jxboss1(player)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        return Jglobals.JX_BOSS_0
    elseif(1 == playerID) then
        return Jglobals.JX_BOSS_1
    elseif(2 == playerID) then
        return Jglobals.JX_BOSS_2
    elseif(3 == playerID) then
        return Jglobals.JX_BOSS_3
    end
end

function DZAPI_GetPlayerOld_Team_Endless(player)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        return Jglobals.endless_old_team_0
    elseif(1 == playerID) then
        return Jglobals.endless_old_team_1
    elseif(2 == playerID) then
        return Jglobals.endless_old_team_2
    elseif(3 == playerID) then
        return Jglobals.endless_old_team_3
    end
end

function DZAPI_GetPlayerOneEndless(player)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        return Jglobals.endless_one_0
    elseif(1 == playerID) then
        return Jglobals.endless_one_1
    elseif(2 == playerID) then
        return Jglobals.endless_one_2
    elseif(3 == playerID) then
        return Jglobals.endless_one_3
    end
end

function DZAPI_GetPlayerOpenGiftNum( player )
    if(player == Player(0)) then
        return Jglobals.OpenGiftNum0
    elseif(player == Player(1)) then
        return Jglobals.OpenGiftNum1
    elseif(player == Player(2)) then
        return Jglobals.OpenGiftNum2
    elseif(player == Player(3)) then
        return Jglobals.OpenGiftNum3
    end
end

function DZAPI_GetPlayerTeamEndless(player)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        return Jglobals.endless_team_0
    elseif(1 == playerID) then
        return Jglobals.endless_team_1
    elseif(2 == playerID) then
        return Jglobals.endless_team_2
    elseif(3 == playerID) then
        return Jglobals.endless_team_3
    end
end

function DZAPI_GetPlayerDoubleEndless(player)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        return Jglobals.Double_endless_one_0
    elseif(1 == playerID) then
        return Jglobals.Double_endless_one_1
    elseif(2 == playerID) then
        return Jglobals.Double_endless_one_2
    elseif(3 == playerID) then
        return Jglobals.Double_endless_one_3
    end
end

function DZAPI_Score_Cost(player, num)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        Jglobals.score0 = Jglobals.score0 - num
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 101 )
    elseif(1 == playerID) then
        Jglobals.score1 = Jglobals.score1 - num
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 102 )
    elseif(2 == playerID) then
        Jglobals.score2 = Jglobals.score2 - num
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 103 )
    elseif(3 == playerID) then
        Jglobals.score3 = Jglobals.score3 - num
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 104 )
    end
end

function DZAPI_HeroExp_Cost(playerID, num)
    if(0 == playerID) then
        Jglobals.HeroExp_AllNum_Player_0 = Jglobals.HeroExp_AllNum_Player_0 + num
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1121 )
    elseif(1 == playerID) then
        Jglobals.HeroExp_AllNum_Player_1 = Jglobals.HeroExp_AllNum_Player_1 + num
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1122 )
    elseif(2 == playerID) then
        Jglobals.HeroExp_AllNum_Player_2 = Jglobals.HeroExp_AllNum_Player_2 + num
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1123 )
    elseif(3 == playerID) then
        Jglobals.HeroExp_AllNum_Player_3 = Jglobals.HeroExp_AllNum_Player_3 + num
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1124 )
    end
end

function DZAPI_SkinPiece_Cost(player, num)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        Jglobals.SkinPiece0 = Jglobals.SkinPiece0 - num
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 21 )
    elseif(1 == playerID) then
        Jglobals.SkinPiece1 = Jglobals.SkinPiece1 - num
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 22 )
    elseif(2 == playerID) then
        Jglobals.SkinPiece2 = Jglobals.SkinPiece2 - num
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 23 )
    elseif(3 == playerID) then
        Jglobals.SkinPiece3 = Jglobals.SkinPiece3 - num
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 24 )
    end
end

function DZAPI_Has_Model(player, SkillID)
    local upgrade = Model_Upgrade_Check(SkillID)
    if("" ~= upgrade and 0 < GetPlayerTechCount(player, GetId(upgrade), true)) then
        return true
    else
        return false
    end
end

local function DZAPI_Set_SkinItem_Str(arr, index, id)
    local i = 0
    while(true)do
        if(nil == arr[i]) then
            return false
        end
        if(50 >= #(arr[i] .. "," .. index)) then
            arr[i] = (arr[i] .. "," .. index)
            Jglobals.ScoreSkin_Index = i
            SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, id )
            return true
        end
        i = i + 1
    end
    return false
end

function DZAPI_SkinPiece_Buy_Forever_item(player, num, value)
    local playerID = GetPlayerId(player)
    local index = Get_Model_Index_By_Upgrade(value)
    local flag = false
    if(0 == playerID) then
        flag = DZAPI_Set_SkinItem_Str(Jglobals.ScoreSkin_Player_0, index, 1001)
    elseif(1 == playerID) then
        flag = DZAPI_Set_SkinItem_Str(Jglobals.ScoreSkin_Player_1, index, 1002)
    elseif(2 == playerID) then
        flag = DZAPI_Set_SkinItem_Str(Jglobals.ScoreSkin_Player_2, index, 1003)
    elseif(3 == playerID) then
        flag = DZAPI_Set_SkinItem_Str(Jglobals.ScoreSkin_Player_3, index, 1004)
    end
    if(flag) then
        DZAPI_SkinPiece_Cost(player, num)
        AddPlayerTechResearched( player, GetId(Model_Upgrade_Check(GetId(value))), 1 )
    else
        DisplayTimedTextToPlayer( player, 0, 0, 3, "存档失败，皮肤碎片归还")
    end
end

function DZAPI_Score_Buy_Forever_item(player, num, value)
    local playerID = GetPlayerId(player)
    local index = Get_Model_Index_By_Upgrade(value)
    local flag = false
    if(0 == playerID) then
        flag = DZAPI_Set_SkinItem_Str(Jglobals.ScoreSkin_Player_0, index, 1001)
    elseif(1 == playerID) then
        flag = DZAPI_Set_SkinItem_Str(Jglobals.ScoreSkin_Player_1, index, 1002)
    elseif(2 == playerID) then
        flag = DZAPI_Set_SkinItem_Str(Jglobals.ScoreSkin_Player_2, index, 1003)
    elseif(3 == playerID) then
        flag = DZAPI_Set_SkinItem_Str(Jglobals.ScoreSkin_Player_3, index, 1004)
    end
    if(flag) then
        DZAPI_Score_Cost(player, num)
        AddPlayerTechResearched( player, GetId(Model_Upgrade_Check(GetId(value))), 1 )
    else
        if num and 0 ~= num then
            DisplayTimedTextToPlayer( player, 0, 0, 3, "存档失败，积分归还")
        end
    end
end

--关于熟练度存档的逻辑
local function DZAPI_Set_HeroExp_Str(playerID, arr, unitID, id, addExp)
    addExp = math.floor(addExp)
    local CurHeroExpArr = {}
    if(0 == playerID) then
        CurHeroExpArr = Player_HeroExp_0
    elseif(1 == playerID) then
        CurHeroExpArr = Player_HeroExp_1
    elseif(2 == playerID) then
        CurHeroExpArr = Player_HeroExp_2
    elseif(3 == playerID) then
        CurHeroExpArr = Player_HeroExp_3
    end

    local tensNum = math.modf((unitID - 1)/10)
    local singleNum = math.fmod(unitID,10)
    if 0 == singleNum then
        singleNum = 10
    end
    if nil ~= arr[tensNum] and "" ~= arr[tensNum] then
        local nowHeroExp = CurHeroExpArr[tensNum][singleNum]
        if nowHeroExp == HeroExp_Total then
            return false
        end

        local curExp = LoadInteger(Jglobals.Pro_HSTB, playerID, unitID)
        local curExpLv = LoadInteger(Jglobals.ProLv_HSTB, playerID, unitID)
        local needExp = needHeroExp[curExpLv + 1] - curExp

        if needExp > addExp then
            SaveInteger(Jglobals.Pro_HSTB, playerID, unitID, curExp + addExp)
        else
            local nowExp = 0
            if curExpLv + 1 >= #needHeroExp then
                nowExp = 0
            else
                nowExp = addExp - needExp
            end
            SaveInteger(Jglobals.Pro_HSTB, playerID, unitID, nowExp)
            SaveInteger(Jglobals.ProLv_HSTB, playerID, unitID, curExpLv + 1)
        end

        nowHeroExp = nowHeroExp + addExp
        if nowHeroExp >= HeroExp_Total then
            nowHeroExp = HeroExp_Total
        end
        CurHeroExpArr[tensNum][singleNum] = nowHeroExp

        local arrStr = ""
        for i, v in pairs(CurHeroExpArr[tensNum]) do
            arrStr = arrStr..v..","
        end
        arr[tensNum] = arrStr
        Jglobals.HeroExp_Index = tensNum
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, id )
        
        return true
    end
    return false
end

local function DZAPI_Add_HeroExp(playerID, arr, unitID, id)    
    local curAllExp = 0
    if(0 == playerID) then
        curAllExp = Jglobals.HeroExp_AllNum_Player_0
    elseif(1 == playerID) then
        curAllExp = Jglobals.HeroExp_AllNum_Player_1
    elseif(2 == playerID) then
        curAllExp = Jglobals.HeroExp_AllNum_Player_2
    elseif(3 == playerID) then
        curAllExp = Jglobals.HeroExp_AllNum_Player_3
    end

    if curAllExp <= 0 then
        print_player(playerID,"|cffFFFF00通用熟练度不足，无法升级|r")
        return
    end

    local curExpLv = LoadInteger(Jglobals.ProLv_HSTB, playerID, unitID)
    if curExpLv < 0 or curExpLv >= #needHeroExp then
        print_player(playerID,"|cffFFFF00英雄熟练度等级已满|r")
        return
    end
    local curExp = LoadInteger(Jglobals.Pro_HSTB, playerID, unitID)
    local needExp = needHeroExp[curExpLv + 1] - curExp

    --升级成功
    if curAllExp >= needExp then
        needExp = needExp
        print_player(playerID,"|cff66CD00该英雄熟练度等级上升至|r"..SetTextColor("Lv"..(curExpLv + 1)))
    --升级失败
    else
        needExp = curAllExp
        print_player(playerID,"|cffFFFF00熟练度不足升级，该英雄熟练度增加|r"..curAllExp)
    end
    --先掉积分吧
    DZAPI_HeroExp_Cost(playerID, -needExp)
    --如果失败了返还下积分
    if false == DZAPI_Set_HeroExp_Str(playerID, arr, unitID, id, needExp) then
        print_player(playerID,"|cffFFFF00升级失败，通用熟练度返还|r")
        DZAPI_HeroExp_Cost(playerID, needExp)
    end
end
--点击升级熟练度逻辑
function DZAPI_HeroExp_Buy_Item(playerID, ItemID)
    local abilListid = Get_ItemData_By_ID(ItemID, "abilList")
    local unitID = S2I(SubString(Get_AbilityData_By_ID(GetId(abilListid), "UnitID1"), 2, 4))

    if(0 == playerID) then
        DZAPI_Add_HeroExp(playerID, Jglobals.HeroExp_Player_0, unitID, 1101)
    elseif(1 == playerID) then
        DZAPI_Add_HeroExp(playerID, Jglobals.HeroExp_Player_1, unitID, 1102)
    elseif(2 == playerID) then
        DZAPI_Add_HeroExp(playerID, Jglobals.HeroExp_Player_2, unitID, 1103)
    elseif(3 == playerID) then
        DZAPI_Add_HeroExp(playerID, Jglobals.HeroExp_Player_3, unitID, 1104)
    end
end

function DZAPI_Click_HeroExp_0()
    -- body
    DZAPI_HeroExp_Buy_Item(0, Jglobals.Choose_Item_ID[0])
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 0 )
end

function DZAPI_Click_HeroExp_1()
    -- body
    DZAPI_HeroExp_Buy_Item(1, Jglobals.Choose_Item_ID[1])
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 0 )
end

function DZAPI_Click_HeroExp_2()
    -- body
    DZAPI_HeroExp_Buy_Item(2, Jglobals.Choose_Item_ID[2])
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 0 )
end

function DZAPI_Click_HeroExp_3()
    -- body
    DZAPI_HeroExp_Buy_Item(3, Jglobals.Choose_Item_ID[3])
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 0 )
end

local ALLEXP_ADD = 50 --50
function DZAPI_Add_HeroExp_AllNum()
    local text = ""
    local add_AllExp = 0
    local flag = 1
    local str = ""
    for i, v in pairs(Player_Index_Arr) do 
        if DZAPI_GetPlayerLv(Player(v)) >= 5 then
            flag = 1 
            str = ""
            if CheckPlayerHasShopItem(v, "SHOPITEM08") then
                flag = flag + 0.5
                str = str .. "|cffEE7621(刀圈助手额外增加50%)|r"
            end
            if CheckPlayerHasShopItem(v, "BOXITEM020") then
                flag = flag + 0.5
                str = str .. "|cffEE7621(修炼手册额外增加50%)|r"
            end
            if DZAPI_Have_TouXiang(Player(v)) then
                flag = flag + 0.5
                str = str .. "|cffEE7621(火女头像额外增加50%)|r"
            end
            if 6 == GAME_LEVEL then
                flag = flag + 0.5
                str = str .. "|cffEE7621(疾速模式额外增加50%通用熟练度)|r"
            end
            add_AllExp = ALLEXP_ADD * flag
            text = "|cFF66CD00您获得了通用熟练度"..add_AllExp.."点。|r"..str
            print_player(v,text)
            print_player(v,"友情提示：通用熟练度可用于图鉴升级英雄熟练度。")
            DZAPI_HeroExp_Cost(v,add_AllExp)
        end
    end
end

local ONEEXP_ADD = 30 --30
function DZAPI_AllHero_AddExp()
    for i, v in pairs(Player_Index_Arr) do
        if DZAPI_GetPlayerLv(Player(v)) >= 5 then
            print_player(v,"|cffffcc00恭喜各位击杀roshan，接下来发放英雄专属熟练度奖励：|r|cffEE7621(具体图鉴内查看)|r")
        end
    end

    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local unit
    local playerID
    local arr
    local unitID
    local id
    local addExp = 30
    local text = ""
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, unit)
        if(IsUnitType(unit, UNIT_TYPE_HERO)) and false == IsUnitIllusion(unit) then
            playerID = GetPlayerId(GetOwningPlayer(unit))
            if DZAPI_GetPlayerLv(Player(playerID)) >= 5 then
               -- unitID = S2I(SubString(StringTypeID(GetUnitTypeId(unit)), 2, 4))
                unitID = S2I(Get_UnitData_By_ID(GetUnitTypeId(unit), "Ubertip"))
                if nil ~= unitID and 0 ~= unitID then
                    if(0 == playerID) then
                        arr = Jglobals.HeroExp_Player_0
                        id = 1101
                    elseif(1 == playerID) then
                        arr = Jglobals.HeroExp_Player_1
                        id = 1102
                    elseif(2 == playerID) then
                        arr = Jglobals.HeroExp_Player_2
                        id = 1103
                    elseif(3 == playerID) then
                        arr = Jglobals.HeroExp_Player_3
                        id = 1104
                    end
                    if CheckPlayerHasShopItem(playerID, "SHOPITEM08") then
                        addExp = ONEEXP_ADD * 1.5
                    else
                        addExp = ONEEXP_ADD
                    end
                    if DZAPI_Set_HeroExp_Str(playerID,arr,unitID,id,addExp) then
                        text = "您的英雄".. GetUnitName(unit).."英雄专属熟练度增加|cffffcc00"..addExp.."|r点。"
                        print_player(playerID, text)
                    end
                end
            end
        end
        if (nil == unit) then break end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

--5级熟练度奖励 每个玩家只能拿一次
function DZAPI_HeroExp_Lv5Reward()
    local finshLv5 = 0
    local text = SetTextColor("恭喜您地图等级达到Lv5，狗作者赠送了",2)..SetTextColor("2000点通用熟练度")..SetTextColor("，请打开图鉴点击英雄旁边的小'+'号查收。",2)
    for i, v in pairs(Player_Index_Arr) do
        if(0 == v) then
            finshLv5 = Jglobals.HeroExp_Lv5Reward_0
        elseif(1 == v) then
            finshLv5 = Jglobals.HeroExp_Lv5Reward_1
        elseif(2 == v) then
            finshLv5 = Jglobals.HeroExp_Lv5Reward_2
        elseif(3 == v) then
            finshLv5 = Jglobals.HeroExp_Lv5Reward_3
        end
        if DZAPI_GetPlayerLv(Player(v)) >= 5 and 1 ~= finshLv5 then
            print_player(v, text)
            DZAPI_HeroExp_Cost(v,2000)
            if(0 == v) then
                Jglobals.HeroExp_Lv5Reward_0 = 1
                SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1151 )
            elseif(1 == v) then
                Jglobals.HeroExp_Lv5Reward_1 = 1
                SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1152 )
            elseif(2 == v) then
                Jglobals.HeroExp_Lv5Reward_2 = 1
                SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1153 )
            elseif(3 == v) then
                Jglobals.HeroExp_Lv5Reward_3 = 1
                SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1154 )
            end
        end
    end
end

function DZAPI_GetPlayerLv( player )
    if(player == Player(0)) then
        return Jglobals.Map_Lv_0
    elseif(player == Player(1)) then
        return Jglobals.Map_Lv_1
    elseif(player == Player(2)) then
        return Jglobals.Map_Lv_2
    elseif(player == Player(3)) then
        return Jglobals.Map_Lv_3
    end
end

--fsfjc
function DZAPI_Score_Check_Cheat( )
    local name = ""
    name = GetPlayerName(Player(0))
    local flag = (1 == Jglobals.Map_Lv_0 and 500 < DZAPI_GetPlayerScroe(Player(0)))
    if(flag or (0 ~= DZAPI_GetPlayerScroe(Player(0)) and (M_SCORE < DZAPI_GetPlayerScroe(Player(0)) or -1 ~= IsInTable(name, RESET_Players)))) then
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 901 )
        DisplayTextToAll("|cffEE0000警告：检测到玩家|r" .. name .. "|cffEE0000存在刷分行为，已被系统清空积分。并且上传平台审核，情节严重会给与封号处理，如有误封，请联系游戏群管理申诉。|r", 13)
    end
    name = GetPlayerName(Player(1))
    flag = (1 == Jglobals.Map_Lv_1 and 500 < DZAPI_GetPlayerScroe(Player(1)))
    if(flag or (0 ~= DZAPI_GetPlayerScroe(Player(1)) and (M_SCORE < DZAPI_GetPlayerScroe(Player(1)) or -1 ~= IsInTable(name, RESET_Players)))) then
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 902 )
        DisplayTextToAll("|cffEE0000警告：检测到玩家|r" .. name .. "|cffEE0000存在刷分行为，已被系统清空积分。并且上传平台审核，情节严重会给与封号处理，如有误封，请联系游戏群管理申诉。|r", 13)
    end
    name = GetPlayerName(Player(2))
    flag = (1 == Jglobals.Map_Lv_2 and 500 < DZAPI_GetPlayerScroe(Player(2)))
    if(flag or (0 ~= DZAPI_GetPlayerScroe(Player(2)) and (M_SCORE < DZAPI_GetPlayerScroe(Player(2)) or -1 ~= IsInTable(name, RESET_Players)))) then
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 903 )
        DisplayTextToAll("|cffEE0000警告：检测到玩家|r" .. name .. "|cffEE0000存在刷分行为，已被系统清空积分。并且上传平台审核，情节严重会给与封号处理，如有误封，请联系游戏群管理申诉。|r", 13)
    end
    name = GetPlayerName(Player(3))
    flag = (1 == Jglobals.Map_Lv_3 and 500 < DZAPI_GetPlayerScroe(Player(3)))
    if(flag or (0 ~= DZAPI_GetPlayerScroe(Player(3)) and (M_SCORE < DZAPI_GetPlayerScroe(Player(3)) or -1 ~= IsInTable(name, RESET_Players)))) then
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 904 )
        DisplayTextToAll("|cffEE0000警告：检测到玩家|r" .. name .. "|cffEE0000存在刷分行为，已被系统清空积分。并且上传平台审核，情节严重会给与封号处理，如有误封，请联系游戏群管理申诉。|r", 13)
    end
end

function DZAPI_InitShop()
    local i = 0
    local name
    while(nil ~= Jglobals.player_0_item[i]) do
        name = Jglobals.player_0_item[i] 
        DZAPI_Shop_Player_0_Item[#DZAPI_Shop_Player_0_Item + 1] = name
        i = i + 1
    end
    i = 0
    while(nil ~= Jglobals.player_1_item[i]) do
        name = Jglobals.player_1_item[i] 
        DZAPI_Shop_Player_1_Item[#DZAPI_Shop_Player_1_Item + 1] = name
        i = i + 1
    end
    i = 0
    while(nil ~= Jglobals.player_2_item[i]) do
        name = Jglobals.player_2_item[i] 
        DZAPI_Shop_Player_2_Item[#DZAPI_Shop_Player_2_Item + 1] = name
        i = i + 1
    end
    i = 0
    while(nil ~= Jglobals.player_3_item[i]) do
        name = Jglobals.player_3_item[i] 
        DZAPI_Shop_Player_3_Item[#DZAPI_Shop_Player_3_Item + 1] = name
        i = i + 1
    end

    i = 0
    while(nil ~= Jglobals.player_0_item_num[i]) do
        name = Jglobals.Item_Num_Shop[i]
        DZAPI_Shop_Player_0_Item[name] = Jglobals.player_0_item_num[i]
        i = i + 1
    end
    i = 0
    while(nil ~= Jglobals.player_1_item_num[i]) do
        name = Jglobals.Item_Num_Shop[i]
        DZAPI_Shop_Player_1_Item[name] = Jglobals.player_1_item_num[i]
        i = i + 1
    end
    i = 0
    while(nil ~= Jglobals.player_2_item_num[i]) do
        name = Jglobals.Item_Num_Shop[i]
        DZAPI_Shop_Player_2_Item[name] = Jglobals.player_2_item_num[i]
        i = i + 1
    end
    i = 0
    while(nil ~= Jglobals.player_3_item_num[i]) do
        name = Jglobals.Item_Num_Shop[i]
        DZAPI_Shop_Player_3_Item[name] = Jglobals.player_3_item_num[i]
        i = i + 1
    end

    --测试商品代码
    if IsDebug then
        -- cur_monLv = 1
        -- next_monLv = cur_monLv + 1
        -- UnlockAllShopItem()
        
        -- Add_Player_Food(200)

        local test = {
            -- "SHOPITEM01",
            -- "SHOPITEM08",--刀圈助手
        }
        for key, value in pairs(test) do
            DZAPI_Shop_Player_0_Item[#DZAPI_Shop_Player_0_Item + 1] = value
            -- DZAPI_Shop_Player_1_Item[#DZAPI_Shop_Player_1_Item + 1] = value
            -- DZAPI_Shop_Player_2_Item[#DZAPI_Shop_Player_2_Item + 1] = value
            -- DZAPI_Shop_Player_3_Item[#DZAPI_Shop_Player_3_Item + 1] = value
        end

        test = {
            -- ["NUMITEM04"] = 5,--遗留珠
        }
        for key, value in pairs(test) do
            DZAPI_Shop_Player_0_Item[key] = value
            -- DZAPI_Shop_Player_1_Item[key] = value
            -- DZAPI_Shop_Player_2_Item[key] = value
            -- DZAPI_Shop_Player_3_Item[key] = value
        end
        
        local unit
        test = {
            -- "i501",--灵魂守卫
        }
        for i, v in pairs(Player_Index_Arr) do
            unit = Player_Build_Unit[v + 1]
            for key, value in pairs(test) do
                UnitAddItem( unit, CreateItem(GetId(value), GetUnitX(unit), GetUnitY(unit)))
            end
        end

        local player
        for i = 0, 3 do
            player = Player(i)
			-- PlayerAddGold(player, 1000000)
            -- PlayerAddWood(player, 1000000)
            -- UnLockAllSkin(player)
        end
    end
end

local DZ_Close_Player = {0, 0, 0, 0}
function DZClosePlayerHelper(playerID)
    if 0 ~= Game_Mode then
        DisplayTimedTextToPlayer( Player(playerID), 0, 0, 3, "|cffffcc00该指令需要在通关最终BOSS之前输入才有效。|r")
        return
    end
    if 1 == DZ_Close_Player[playerID + 1] then
        DisplayTimedTextToPlayer( Player(playerID), 0, 0, 3, "|cffffcc00您已经关闭过刀圈助手了。|r")
        return
    end
    local arr
    if(0 == playerID) then
        arr = DZAPI_Shop_Player_0_Item
    elseif(1 == playerID) then
        arr = DZAPI_Shop_Player_1_Item
    elseif(2 == playerID) then
        arr = DZAPI_Shop_Player_2_Item
    elseif(3 == playerID) then
        arr = DZAPI_Shop_Player_3_Item
    end
    local index = IsInTable("SHOPITEM08", arr)
    if(-1 == index)then
        DisplayTimedTextToPlayer( Player(playerID), 0, 0, 3, "|cffffcc00无效指令（您当前没有刀圈助手）|r")
        return
    end
    if(-1 == IsInTable("SHOPITEM01", arr) and -1 == IsInTable("SHOPITEM49", arr))then
        DisplayTimedTextToPlayer( Player(playerID), 0, 0, 3, "|cffffcc00无效指令（您当前没有赞助特权，助手功能已经是失效状态！）|r")
        return
    end
    local worker = Player_Build_Unit[playerID + 1]
    if nil == worker then
        DisplayTimedTextToPlayer( Player(playerID), 0, 0, 3, "|cffffcc00工人不存在！|r")
        return
    end
    UnitRemoveAbility(worker, GetId("J006"))
    UnitRemoveAbility(worker, GetId("J007"))
    UnitAddAbility(worker, GetId("J001"))
    UnitMakeAbilityPermanent( worker, true, GetId("J001") )
    DisplayTextToAll("|cffffcc00玩家|r" .. GetPlayerNameStr(Player(playerID)) .. "|cffffcc00已经关闭了本局的助手功能！（本局内无法恢复）|r", 5)
    arr[index] = ""
    DZ_Close_Player[playerID + 1] = 1
end

function CheckPlayerHasShopNumItem(playerID, key)
    local arr
    if(0 == playerID) then
        arr = DZAPI_Shop_Player_0_Item
    elseif(1 == playerID) then
        arr = DZAPI_Shop_Player_1_Item
    elseif(2 == playerID) then
        arr = DZAPI_Shop_Player_2_Item
    elseif(3 == playerID) then
        arr = DZAPI_Shop_Player_3_Item
    end
    return arr[key] or 0
end

--使用次数道具
function PlayerUseShopNumItem(playerID, key, useNum)
    if 0 >= useNum then return false end
    local arr
    local index = 1155
    if(0 == playerID) then
        arr = DZAPI_Shop_Player_0_Item
        index = 1155
    elseif(1 == playerID) then
        arr = DZAPI_Shop_Player_1_Item
        index = 1156
    elseif(2 == playerID) then
        arr = DZAPI_Shop_Player_2_Item
        index = 1157
    elseif(3 == playerID) then
        arr = DZAPI_Shop_Player_3_Item
        index = 1158
    end
    local num = arr[key]
    if num and 0 < num and useNum <= num then
        arr[key] = num - useNum
        Jglobals.useShopItemNum = useNum
        Jglobals.useShopItemKey = key
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, index)
        return true
    else
        return false
    end
end

function CheckPlayerHasShopItem(playerID, key)
    local arr
    if(0 == playerID) then
        arr = DZAPI_Shop_Player_0_Item
    elseif(1 == playerID) then
        arr = DZAPI_Shop_Player_1_Item
    elseif(2 == playerID) then
        arr = DZAPI_Shop_Player_2_Item
    elseif(3 == playerID) then
        arr = DZAPI_Shop_Player_3_Item
    end
    if(-1 ~= IsInTable(key, arr))then
        return true
    else
        return false
	end
end
--新手礼包判断
function CheckPlayerHasGiftPackage(playerID)
    local arr
    if(0 == playerID) then
        arr = DZAPI_Shop_Player_0_Item
    elseif(1 == playerID) then
        arr = DZAPI_Shop_Player_1_Item
    elseif(2 == playerID) then
        arr = DZAPI_Shop_Player_2_Item
    elseif(3 == playerID) then
        arr = DZAPI_Shop_Player_3_Item
    end
    if -1 ~= IsInTable("SHOPITEM50", arr) or 6 > DZAPI_GetPlayerLv(Player(playerID)) then
        return true
    else
        return false
	end
end

--是否有赞助 
function CheckPlayerHasZanZhu(playerID)
    local arr
    if(0 == playerID) then
        arr = DZAPI_Shop_Player_0_Item
    elseif(1 == playerID) then
        arr = DZAPI_Shop_Player_1_Item
    elseif(2 == playerID) then
        arr = DZAPI_Shop_Player_2_Item
    elseif(3 == playerID) then
        arr = DZAPI_Shop_Player_3_Item
    end
    if -1 ~= IsInTable("SHOPITEM01", arr) or -1 ~= IsInTable("SHOPITEM49", arr) then
        return true
    else
        return false
	end
end

--获得有赞助的玩家组 
function GetPlayerArrZanZhu()
    local playerArr = {}
    for i, v in pairs(Player_Index_Arr) do
        if CheckPlayerHasZanZhu(v) then
            playerArr[#playerArr + 1] = Player(v)
        end
    end
    return playerArr
end

--防止刷商城道具
local function Check_Player_Shop_Item( playerIndex )
    local itemArr
    if(0 == playerID) then
        itemArr = DZAPI_Shop_Player_0_Item
    elseif(1 == playerID) then
        itemArr = DZAPI_Shop_Player_1_Item
    elseif(2 == playerID) then
        itemArr = DZAPI_Shop_Player_2_Item
    elseif(3 == playerID) then
        itemArr = DZAPI_Shop_Player_3_Item
    end
end

function DZAPI_Check_Player_Shop_Item( )
    Check_Player_Shop_Item(0)
    Check_Player_Shop_Item(1)
    Check_Player_Shop_Item(2)
    Check_Player_Shop_Item(3)
end

function Players_HasItem(key1,key2)
    local playerArr = {}
    for i, v in pairs(Player_Index_Arr) do
        if(CheckPlayerHasShopItem(v, key1)) or (CheckPlayerHasShopItem(v, key2)) then
            playerArr[#playerArr + 1] = Player(v)
        end
    end
    return playerArr
end

--圣诞奖励
local ChristmasFlag = {0,0,0,0} --0:未领取 1：手动领取 2：自动领取
function GetChristmasReward(player, isAuto)
    local playerID = GetPlayerId(player)
    if 0 == ChristmasFlag[playerID + 1] then
        SetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + 200)
        if isAuto then
            ChristmasFlag[playerID + 1] = 2
		    DisplayTimedTextToPlayer( player, 0, 0, 5, "自动领取圣诞福利，金币+200。")
        else
            ChristmasFlag[playerID + 1] = 1
		    DisplayTimedTextToPlayer( player, 0, 0, 5, "成功输入圣诞指令，金币+200。")
        end
    else
        if 2 == ChristmasFlag[playerID + 1] then
		    DisplayTimedTextToPlayer( player, 0, 0, 5, "已为您已经自动领取了圣诞福利。")
        elseif not isAuto then
		    DisplayTimedTextToPlayer( player, 0, 0, 5, "您该局已经领取过圣诞福利了。")
        end
    end
end
function AutoGetChristmas(player)
    local playerID = GetPlayerId(player)
    if(0 == playerID) then
        if 1 ~= Jglobals.Christmas_Reward_0 then return end
    elseif(1 == playerID) then
        if 1 ~= Jglobals.Christmas_Reward_1 then return end
    elseif(2 == playerID) then
        if 1 ~= Jglobals.Christmas_Reward_2 then return end
    elseif(3 == playerID) then
        if 1 ~= Jglobals.Christmas_Reward_3 then return end
    end
    GetChristmasReward(player, true)
end

DIAPI_CSCORE_ALREADY = false
function DZAPI_CSCORE_SET1(playerIndex)
    if(0 == playerIndex) then
        Jglobals.CScore0 = Jglobals.CScore0 - 10
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 41 )
    elseif(1 == playerIndex) then
        Jglobals.CScore1 = Jglobals.CScore1 - 10
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 42 )
    elseif(2 == playerIndex) then
        Jglobals.CScore2 = Jglobals.CScore2 - 10
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 43 )
    elseif(3 == playerIndex) then
        Jglobals.CScore3 = Jglobals.CScore3 - 10
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 44 )
    end
end
DIAPI_CSCORE_FLAG = false
function DZAPI_CSCORE_SET2(playerIndex)
    if(0 == playerIndex) then
        Jglobals.CScore0 = Jglobals.CScore0 + 10
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 41 )
    elseif(1 == playerIndex) then
        Jglobals.CScore1 = Jglobals.CScore1 + 10
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 42 )
    elseif(2 == playerIndex) then
        Jglobals.CScore2 = Jglobals.CScore2 + 10
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 43 )
    elseif(3 == playerIndex) then
        Jglobals.CScore3 = Jglobals.CScore3 + 10
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 44 )
    end
end

function DZAPI_CSCORE_SET3(playerIndex)
    if(0 == playerIndex) then
        Jglobals.CScore0 = Jglobals.CScore0 + 15
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 41 )
    elseif(1 == playerIndex) then
        Jglobals.CScore1 = Jglobals.CScore1 + 15
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 42 )
    elseif(2 == playerIndex) then
        Jglobals.CScore2 = Jglobals.CScore2 + 15
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 43 )
    elseif(3 == playerIndex) then
        Jglobals.CScore3 = Jglobals.CScore3 + 15
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 44 )
    end
end

function DZAPI_CSCORE_SET4(playerIndex)
    if(0 == playerIndex) then
        return Jglobals.CScore0
    elseif(1 == playerIndex) then
        return Jglobals.CScore1
    elseif(2 == playerIndex) then
        return Jglobals.CScore2
    elseif(3 == playerIndex) then
        return Jglobals.CScore3
    end
end

function DZAPI_CSCORE_SET5(playerIndex)
    if(0 == playerIndex) then
        Jglobals.CScore0 = Jglobals.CScore0 + 5
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 41 )
    elseif(1 == playerIndex) then
        Jglobals.CScore1 = Jglobals.CScore1 + 5
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 42 )
    elseif(2 == playerIndex) then
        Jglobals.CScore2 = Jglobals.CScore2 + 5
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 43 )
    elseif(3 == playerIndex) then
        Jglobals.CScore3 = Jglobals.CScore3 + 5
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 44 )
    end
end

function DZAPI_ACT_SCORE_RESET(player)
    if(Player(0) == player) then
        if(0 ~= Jglobals.ActScore0) then
            Jglobals.ActScore0 = 0
            SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 51 )
        end
    elseif(Player(1) == player) then
        if(0 ~= Jglobals.ActScore1) then
            Jglobals.ActScore1 = 0
            SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 52 )
        end
    elseif(Player(2) == player) then
        if(0 ~= Jglobals.ActScore2) then
            Jglobals.ActScore2 = 0
            SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 53 )
        end
    elseif(Player(3) == player) then
        if(0 ~= Jglobals.ActScore3) then
            Jglobals.ActScore3 = 0
            SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 54 )
        end
    end
end

function DZAPI_ACT_SCORE_SET(player, changeNum)
    if(Player(0) == player) then
        Jglobals.ActScore0 = Jglobals.ActScore0 + changeNum
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 51 )
    elseif(Player(1) == player) then
        Jglobals.ActScore1 = Jglobals.ActScore1 + changeNum
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 52 )
    elseif(Player(2) == player) then
        Jglobals.ActScore2 = Jglobals.ActScore2 + changeNum
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 53 )
    elseif(Player(3) == player) then
        Jglobals.ActScore3 = Jglobals.ActScore3 + changeNum
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 54 )
    end
end

function DZAPI_OpenGiftNum_Update(player)
    if(Player(0) == player) then
        Jglobals.OpenGiftNum0 = Jglobals.OpenGiftNum0 + 1
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 61 )
    elseif(Player(1) == player) then
        Jglobals.OpenGiftNum1 = Jglobals.OpenGiftNum1 + 1
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 62 )
    elseif(Player(2) == player) then
        Jglobals.OpenGiftNum2 = Jglobals.OpenGiftNum2 + 1
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 63 )
    elseif(Player(3) == player) then
        Jglobals.OpenGiftNum3 = Jglobals.OpenGiftNum3 + 1
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 64 )
    end
end

function DZAPI_OpenGiftNum_Reset(player)
    if(Player(0) == player) then
        Jglobals.OpenGiftNum0 = 0
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 61 )
    elseif(Player(1) == player) then
        Jglobals.OpenGiftNum1 = 0
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 62 )
    elseif(Player(2) == player) then
        Jglobals.OpenGiftNum2 = 0
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 63 )
    elseif(Player(3) == player) then
        Jglobals.OpenGiftNum3 = 0
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 64 )
    end
end

function DZAPI_GetPlayerOpenFuDaiNum(player)
    if(player == Player(0)) then
        return Jglobals.OpenFuDaiNum0
    elseif(player == Player(1)) then
        return Jglobals.OpenFuDaiNum1
    elseif(player == Player(2)) then
        return Jglobals.OpenFuDaiNum2
    elseif(player == Player(3)) then
        return Jglobals.OpenFuDaiNum3
    end
end

function DZAPI_OpenFuDaiNum_Update(player)
    if(Player(0) == player) then
        Jglobals.OpenFuDaiNum0 = Jglobals.OpenFuDaiNum0 + 1
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 65 )
    elseif(Player(1) == player) then
        Jglobals.OpenFuDaiNum1 = Jglobals.OpenFuDaiNum1 + 1
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 66 )
    elseif(Player(2) == player) then
        Jglobals.OpenFuDaiNum2 = Jglobals.OpenFuDaiNum2 + 1
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 67 )
    elseif(Player(3) == player) then
        Jglobals.OpenFuDaiNum3 = Jglobals.OpenFuDaiNum3 + 1
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 68 )
    end
end

function DZAPI_OpenFuDaiNum_Reset(player)
    if(Player(0) == player) then
        Jglobals.OpenFuDaiNum0 = 0
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 65 )
    elseif(Player(1) == player) then
        Jglobals.OpenFuDaiNum1 = 0
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 66 )
    elseif(Player(2) == player) then
        Jglobals.OpenFuDaiNum2 = 0
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 67 )
    elseif(Player(3) == player) then
        Jglobals.OpenFuDaiNum3 = 0
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 68 )
    end
end

function DZAPI_SCROE_UPDATE(player, addNum)
    if(Player(0) == player) then
        Jglobals.score0 = Jglobals.score0 + addNum
    elseif(Player(1) == player) then
        Jglobals.score1 = Jglobals.score1 + addNum
    elseif(Player(2) == player) then
        Jglobals.score2 = Jglobals.score2 + addNum
    elseif(Player(3) == player) then
        Jglobals.score3 = Jglobals.score3 + addNum
    end
end

function DZAPI_Christmas_Reward(player)
    if(Player(0) == player) then
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1159)
    elseif(Player(1) == player) then
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1160)
    elseif(Player(2) == player) then
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1161)
    elseif(Player(3) == player) then
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1162)
    end
end

--获取精锐通关难度
function DZAIP_GetJingRuiLV(player)
    local lv = 0
    if(Player(0) == player) then
        lv = Jglobals.jingRui_Lv_0
    elseif(Player(1) == player) then
        lv = Jglobals.jingRui_Lv_1
    elseif(Player(2) == player) then
        lv = Jglobals.jingRui_Lv_2
    elseif(Player(3) == player) then
        lv = Jglobals.jingRui_Lv_3
    end
    return lv or 0
end

--保存精锐通关难度
function DZAIP_SetJingRuiLV(player, lv)
    if not lv then return end
    if 1 > lv or 9 < lv then return end
    local maxLv = DZAIP_GetJingRuiLV(player)
    if maxLv >= lv then return end

    if(Player(0) == player) then
        Jglobals.jingRui_Lv_0 = lv
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1163)
    elseif(Player(1) == player) then
        Jglobals.jingRui_Lv_1 = lv
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1164)
    elseif(Player(2) == player) then
        Jglobals.jingRui_Lv_2 = lv
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1165)
    elseif(Player(3) == player) then
        Jglobals.jingRui_Lv_3 = lv
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1166)
    end
end

--获取精锐道具信息
function DZAIP_GetJRItem_Data(playerID, lv)
    local str = ""
    if 0 == playerID then
        str = Jglobals.JRItem_Save_0[lv]
    elseif 1 == playerID then
        str = Jglobals.JRItem_Save_1[lv]
    elseif 2 == playerID then
        str = Jglobals.JRItem_Save_2[lv]
    elseif 3 == playerID then
        str = Jglobals.JRItem_Save_3[lv]
    end
    local pro = 30
    local arr = {}
    local index = 0
    for value in string.gmatch(str, "%d+") do
        index = index + 1
        if 1 == index then
            pro = pro + tonumber(value)
        else
            arr[index - 1] = tonumber(value)
        end
    end

    return arr, pro
end

--解锁精锐道具
function DZAIP_SetJRItem_Unlock(playerID, lv, index)
    local arr, pro = DZAIP_GetJRItem_Data(playerID, lv)
    arr[index] = 1
    local str = "0"
    for _, value in pairs(arr) do
        str = str .. "," .. value
    end

    Jglobals.JRItem_SaveIndex = lv
    if 0 == playerID then
        Jglobals.JRItem_Save_0[lv] = str
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1167)
    elseif 1 == playerID then
        Jglobals.JRItem_Save_1[lv] = str
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1168)
    elseif 2 == playerID then
        Jglobals.JRItem_Save_2[lv] = str
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1169)
    elseif 3 == playerID then
        Jglobals.JRItem_Save_3[lv] = str
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1170)
    end
end

--增加精锐道具掉落概率
function DZAIP_SetJRItem_Pro(playerID, lv, pro)
    local arr = DZAIP_GetJRItem_Data(playerID, lv)
    pro = pro - 30
    if pro < 0 then pro = 0 end
    local str = "" .. pro
    for _, value in pairs(arr) do
        str = str .. "," .. value
    end

    Jglobals.JRItem_SaveIndex = lv
    if 0 == playerID then
        Jglobals.JRItem_Save_0[lv] = str
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1167)
    elseif 1 == playerID then
        Jglobals.JRItem_Save_1[lv] = str
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1168)
    elseif 2 == playerID then
        Jglobals.JRItem_Save_2[lv] = str
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1169)
    elseif 3 == playerID then
        Jglobals.JRItem_Save_3[lv] = str
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1170)
    end
end

function UnlockAllShopItem()
    local i = 0
    while(nil ~= Jglobals.Item_Time_Shop[i]) do
        name = Jglobals.Item_Time_Shop[i]
        DZAPI_Shop_Player_0_Item[#DZAPI_Shop_Player_0_Item + 1] = name
        DZAPI_Shop_Player_1_Item[#DZAPI_Shop_Player_1_Item + 1] = name
        DZAPI_Shop_Player_2_Item[#DZAPI_Shop_Player_2_Item + 1] = name
        DZAPI_Shop_Player_3_Item[#DZAPI_Shop_Player_3_Item + 1] = name
        i = i + 1
    end
end