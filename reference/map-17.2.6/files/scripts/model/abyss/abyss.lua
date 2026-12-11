
local japi = require "jass.japi"
Abyss_Desc = {
    {"金币小鸡（福利）", "移动速度快，免疫控制", 60, "", "ma01"},
    --{"娜迦海妖", "分身，海妖之歌", 150, "", "ma02"},
    {"全能骑士", "洗礼，驱逐，守护天使，退化光环", 150, "i800", "ma03"},
    --{"小小", "山崩，投掷，崎岖外表，长大", 150, "", "ma04"},
    --{"先知", "召唤树人，发芽，传送", 150, "", "ma05"},
    {"遗忘法师", "幽冥爆轰，衰老，幽冥守卫，生命汲取", 150, "", "ma06"},
    {"深渊巨龙", "？？？", 150, "", "ma99"}
}
Abyss_Damage = {0, 0, 0, 0}
Abyss_Help_Count = {0, 0, 0, 0}
Abyss_Cur_Lv = 0
Abyss_Cur_Rank_Lv = 0
Abyss_timer_dialog_ready = nil
Abyss_timer_dialog_comming = nil
Abyss_timer_dialog_dur = nil
Abyss_dur_timer = nil
Abyss_damage_timer = nil
Abyss_Skill_Desc = true
local Abyss_Chance_count = 4
local Abyss_BOSS_Life_before = 400000
local Abyss_BOSS_Cur_Life = 0
local Abyss_Rank_Time = 0
local Abyss_timer_ready = nil
local Abyss_gold_bless = {}
local Abyss_gold_timer
local Abyss_FirstBoss_timer
local Abyss_Choose_Hero_Loc = {}
local Abyss_ready_time = 240
local Abyss_ready_music_timer
local Abyss_fight_music_timer_1
local Abyss_fight_music_timer_2
local Abyss_ready_music_time_count = 160
local Abyss_fight_music_time_count_1 = 120
local Abyss_fight_music_time_count_2 = 45
local Abyss_Lv_Flg
local protect_time_falg = false
Abyss_All_unit_Loc = {}
Abyss_All_item_Loc = {}
Abyss_BOSS = nil
function Abyss_Init()
    for i, v in pairs(Player_Build_Unit) do
        UnitRemoveAbility( v, GetId('J001') )
        UnitRemoveAbility( v, GetId('J006') )
        UnitRemoveAbility( v, GetId('J004') )
        UnitRemoveAbility( v, GetId('J005') )
        if(CheckPlayerHasShopItem(GetPlayerId(GetOwningPlayer(v)), "SHOPITEM08") and CheckPlayerHasZanZhu(GetPlayerId(GetOwningPlayer(v))))then
            UnitAddItem( v, CreateItem(GetId('i236'), GetUnitX(v), GetUnitY(v)) )
        end
        WAbility_Remove()
    end
    ShowAbyssShop()
    Multiboard_Abyss_Start()
    delayTimeRunFunc(Abyss_Start_New_Turn, 30)
    DisplayTextToAll("|cffffcc00深渊规则：|r", 25)
    DisplayTextToAll("|cffffcc001、前3关为试炼关卡，第4关‘深渊巨龙’开始记录层数存档。|r", 25)
    DisplayTextToAll("|cffffcc002、每关会有一个准备阶段，工人会多一个“解放英雄”的技能，使用该技能选择一个的英雄出战该层。|r", 25)
    DisplayTextToAll("|cffffcc003、每个玩家每关最多|r|cFFF00000只能选择一个英雄|r|cffffcc00出战|r。", 25)
    DisplayTextToAll("|cffffcc004、所有英雄取消“变强资格”，橙装以上装备可以随意佩戴。|r", 25)
    DisplayTextToAll("|cffffcc005、一共有5次失败机会。|r", 25)
    Abyss_Lv_Flg = 1 - 0.2 * (4 - GetArrRealLen(Player_Index_Arr))
    DisplayTextToAll("|cffffcc006、当前玩家为|r|cFFEE7621" .. GetArrRealLen(Player_Index_Arr) .. "|r|cffffcc00人，BOSS血量为原来的|r|cFFF00000" .. math.floor( Abyss_Lv_Flg * 100 )  .. "%。|r", 25)
    --[[ DisplayTextToAll("|cFFF00000提示：由于第一层金币小鸡存在异步问题，金币小鸡已经下线整改中，暂时跳过第一层。每个玩家补偿10000金币。|r", 25)

    SetPlayerState( Player(0), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(0), PLAYER_STATE_RESOURCE_GOLD) + 10000)
    SetPlayerState( Player(1), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(1), PLAYER_STATE_RESOURCE_GOLD) + 10000)
    SetPlayerState( Player(2), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(2), PLAYER_STATE_RESOURCE_GOLD) + 10000)
    SetPlayerState( Player(3), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(3), PLAYER_STATE_RESOURCE_GOLD) + 10000) ]]

    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, unit)
        if(IsUnitType(unit, UNIT_TYPE_HERO)) then
            for i = 1, 13 do
                if(10 > i) then
                    UnitRemoveAbility(unit, GetId("P00" .. i))
                else
                    UnitRemoveAbility(unit, GetId("P0" .. i))
                end
            end
        end
        if (nil == unit) then break end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

function Abyss_gold_bless_use( )
    local gold = math.floor( GetRandomInt(100, 300) ) 
    DisplayTextToAll("|cffffcc00金元宝被捡起，所有玩家获得" .. gold .. "金币|r", 3)
    SetPlayerState( Player(0), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(0), PLAYER_STATE_RESOURCE_GOLD) + gold)
    SetPlayerState( Player(1), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(1), PLAYER_STATE_RESOURCE_GOLD) + gold)
    SetPlayerState( Player(2), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(2), PLAYER_STATE_RESOURCE_GOLD) + gold)
    SetPlayerState( Player(3), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(3), PLAYER_STATE_RESOURCE_GOLD) + gold)
end

function Abyss_Damage_Event()
    local attacker = GetEventDamageSource()
    if(nil == attacker) then
        return
    end
    local defUnit = GetTriggerUnit()
    local realAtker = attacker
    if(IsTemp(attacker)) then
        realAtker = Tower_ALL[GetUnitUserData(attacker)]
    end
    Abyss_Damage[GetPlayerId(GetOwningPlayer(realAtker)) + 1] = Abyss_Damage[GetPlayerId(GetOwningPlayer(realAtker)) + 1] + math.floor(japi.GetEventDamage(0))
    --金币小鸡
    if(GetUnitTypeId(defUnit) == GetId('ma01')) then
        local damage = japi.GetEventDamage(0)
        local randomNum = GetRandomInt(1, 100)
        if(12 > randomNum and 50 < damage) then
            Abyss_gold_bless[#Abyss_gold_bless + 1] = CreateItem(GetId("i421"), GetUnitX(defUnit) + GetRandomInt( 1, 500) - 250, GetUnitY(defUnit) + GetRandomInt( 1, 500) - 250)
        end
        japi.EXSetEventDamage(0)
    --龙群减伤
    elseif(GetUnitTypeId(defUnit) == GetId('ma99') and nil ~= N565_Temps) then
        local damageFlg = 1
        for i, v in pairs(N565_Temps) do
            if(0 < GetUnitState(v, UNIT_STATE_LIFE)) then
                damageFlg = damageFlg - 0.01
            end
        end
        if(0 > damageFlg) then
            damageFlg = 0 
        end
        japi.EXSetEventDamage(japi.GetEventDamage(0) * damageFlg)
    end
end

local function gold_bless_eat( )
    if(GetId('i421') == GetItemTypeId(GetEnumItem()) and 0 < GetWidgetLife(GetEnumItem())) then
        SetWidgetLife( GetEnumItem(), 0.00 )
        --RemoveItem(GetEnumItem())
        Abyss_gold_bless_use()
    end
end

local function Abyss_gold_timer_rate( )
    local unitX
    local unitY
    for i, v in pairs(J003_Hero) do
        unitX = GetUnitX(v)
        unitY = GetUnitY(v)

        EnumItemsInRect(
            Rect(unitX - 200, unitY - 200, unitX + 200, unitY + 200), 
            nil,
            gold_bless_eat
        )
    end
end

local function Abyss_FirstBoss_timer_rate()
    if(nil == Abyss_BOSS) then
        return
    end
    PauseUnit( Abyss_BOSS, false )
    SetUnitFlyHeight( Abyss_BOSS, GetUnitDefaultFlyHeight(defUnit), 0.00 )
    UnitRemoveBuffs( Abyss_BOSS, false, true )
end

local function Abyss_damage_rate( )
    if(nil == Abyss_BOSS or 0 >= GetUnitState(Abyss_BOSS, UNIT_STATE_LIFE)) then
        return
    end
    for i,v in pairs(J003_Hero) do
        if(1200 > GetDistance(v, Abyss_BOSS) and 0 >= GetUnitAbilityLevel(Abyss_BOSS, GetId('Avul'))) then
            SetPhyDamage( v, Abyss_BOSS, 1 )
            break
        end
    end
end

local function GetBOSSLife()
    return math.floor(Abyss_BOSS_Life_before * 1.2 ^ ((Abyss_Cur_Rank_Lv + 1) * 0.5) ) * Abyss_Lv_Flg
end

local function GetBOSSMana()
    return (Abyss_Cur_Rank_Lv + 1) * 5000
end

local function Abyss_Monster_Show(locA, locB_index)
    Abyss_HideText()
    local locB = GetRectCenter(pos_arr_monster_path[locB_index])
    local monName = Abyss_Desc[Abyss_Cur_Lv][5]
    Abyss_BOSS = CreateUnitAtLoc(Player(11), GetId(monName), locA, 0)
    SetUnitUserData(Abyss_BOSS, tonumber("10050" .. locB_index))
    SetUnitState( Abyss_BOSS, UNIT_STATE_MAX_MANA, GetUnitState(Abyss_BOSS, UNIT_STATE_MAX_MANA) )
    SetUnitState( Abyss_BOSS, UNIT_STATE_MANA, GetUnitState(Abyss_BOSS, UNIT_STATE_MAX_MANA) )
    SetUnitState( Abyss_BOSS, UNIT_STATE_MAX_LIFE, GetUnitState(Abyss_BOSS, UNIT_STATE_MAX_LIFE) * Abyss_Lv_Flg)
    SetUnitState( Abyss_BOSS, UNIT_STATE_LIFE, GetUnitState(Abyss_BOSS, UNIT_STATE_MAX_LIFE))
    --深渊巨龙
    if(Abyss_Cur_Lv == #Abyss_Desc) then
        UnitRemoveAbility(Abyss_BOSS, GetId('Avul'))
        SetUnitState( Abyss_BOSS, UNIT_STATE_MAX_MANA, GetBOSSMana() )
        SetUnitState( Abyss_BOSS, UNIT_STATE_MANA, GetUnitState(Abyss_BOSS, UNIT_STATE_MAX_MANA) )
        SetUnitState( Abyss_BOSS, UNIT_STATE_MAX_LIFE, GetBOSSLife())
        SetUnitState( Abyss_BOSS, UNIT_STATE_LIFE, GetUnitState(Abyss_BOSS, UNIT_STATE_MAX_LIFE))
        Abyss_BOSS_AblLv()
    end
    if(0 < Abyss_BOSS_Cur_Life) then
        SetUnitState( Abyss_BOSS, UNIT_STATE_LIFE, Abyss_BOSS_Cur_Life)
    end
    
    CheckAbiltity(Abyss_BOSS)
	RemoveGuardPosition(Abyss_BOSS)
    IssuePointOrderLoc(Abyss_BOSS, "move", locB)
    CreateDamageTrig(Abyss_BOSS, locB_index)
    RemoveLocation(locB)
    if(1 == Abyss_Cur_Lv) then
        --EnumItemsInRect
        --Abyss_gold_timer = CreateTimer()
        --TimerStart(Abyss_gold_timer, 0.2, true, Abyss_gold_timer_rate)
        Abyss_FirstBoss_timer = CreateTimer()
        TimerStart(Abyss_FirstBoss_timer, 0.8, true, Abyss_FirstBoss_timer_rate)
    end
    SetUnitPathing( Abyss_BOSS, false )
    Abyss_damage_timer = CreateTimer()
    TimerStart(Abyss_damage_timer, 3, true, Abyss_damage_rate)
end

local function damage_sort( )
    local damage
    local player
    local playerDamageArr = {}
    local obj = {}
    DisplayTextToAll("|cffffcc00伤害排名：|r", 10)
    for i,v in pairs(Abyss_Damage) do
        damage = Abyss_Damage[i]
        if(0 < damage) then
            playerDamageArr[#playerDamageArr + 1] = {i, damage}
        end
    end
    local gold = 0
    table.sort( playerDamageArr, function(a,b) return a[2] > b[2] end )
    for i,v in pairs(playerDamageArr) do
        obj = playerDamageArr[i]
        player = Player(obj[1] - 1)
        --gold = math.floor(obj[2] / 17 * Gold_Damage_Flag)  + cur_monLv * 125
        --SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + gold )
        DisplayTextToAll("|cffffcc00NO." .. i .. "、|r" .. GetPlayerNameStr(player) .. "|cffffcc00：" .. "伤害|r[|cffCD2626" .. math.floor(obj[2]) .. "|r]", 10)
    end
    if(1 < Abyss_Cur_Lv) then
        DisplayTextToAll("|cffEE7621恭喜！所有玩家奖励一个深渊礼包|r", 10)
        for i, v in pairs(Player_Build_Unit) do
            UnitAddItem( v, CreateItem(GetId('i237'), GetUnitX(v), GetUnitY(v)) )
        end
    end
end

local function round_end( )
    StopMusic( true )
    if(nil ~= Abyss_dur_timer) then
        DestroyTimer(Abyss_dur_timer)
    end
    if(nil ~= Abyss_timer_dialog_dur) then
        DestroyTimerDialog(Abyss_timer_dialog_dur)
    end
    if(nil ~= Abyss_damage_timer) then
        DestroyTimer(Abyss_damage_timer)
    end
    if(nil ~= Abyss_ready_music_timer) then
        DestroyTimer(Abyss_ready_music_timer)
    end
    if(nil ~= Abyss_fight_music_timer_1) then
        DestroyTimer(Abyss_fight_music_timer_1)
    end
    if(nil ~= Abyss_fight_music_timer_2) then
        DestroyTimer(Abyss_fight_music_timer_2)
    end
    Abyss_dur_timer = nil
    Abyss_timer_dialog_dur = nil
    Abyss_damage_timer = nil
    Abyss_ready_music_timer = nil
    Abyss_fight_music_timer_1 = nil
    Abyss_fight_music_timer_2 = nil
    for i, v in pairs(Abyss_All_unit_Loc) do
        ShowUnit(v[1], true)
        SetUnitPositionLoc(v[1], v[2])
        SetUnitOwner( v[1], Player(v[3]), true )
        if(-1 == IsInTable(v[1], Player_Build_Unit)) then
            japi.EXSetUnitMoveType( v[1], 0x01 )
        end
    end
    for i, v in pairs(Abyss_All_item_Loc) do
        --SetItemPosition(v[1], v[2], v[3])
        SetItemVisible(v[1], true)
    end
    Abyss_All_item_Loc = {}
    Abyss_All_unit_Loc = {}
    for i, v in pairs(J003_Hero) do
        -- UnitAddAbility(v, GetId("A000"))
        UnitAddAbility(v, GetId("T033"))
        UnitRemoveAbility(v, GetId('P100'))
        -- UnitMakeAbilityPermanent( v, true, GetId("A000") )
        UnitMakeAbilityPermanent( v, true, GetId("T033") )
        SetUnitPositionLoc(v, Abyss_Choose_Hero_Loc[i])
        japi.EXSetUnitMoveType( v, 0x01 )
    end
    
    
    Abyss_Choose_Hero_Loc = {}
    J003_Hero = {}
    J003_Temp = {}

    --FogMaskEnableOff()
    --FogEnableOff()
    
    if(1 == Abyss_Cur_Lv) then
        --DestroyTimer(Abyss_gold_timer)
        DestroyTimer(Abyss_FirstBoss_timer)
        for i, v in pairs(Abyss_gold_bless) do
            if(nil ~= v) then
                RemoveItem(v)
            end
        end
        Abyss_gold_bless = {}
        RemoveUnit(Abyss_BOSS)
    elseif(nil ~= Abyss_BOSS and 0 < GetUnitState(Abyss_BOSS, UNIT_STATE_LIFE)) then
        if(0 < Abyss_Chance_count) then
            DisplayTextToAll("|cffffcc00挑战失败，你们还有" .. Abyss_Chance_count .. "次机会。|r", 6)
            Abyss_Chance_count = Abyss_Chance_count - 1
            Abyss_Cur_Lv = Abyss_Cur_Lv - 1
            Abyss_BOSS_Cur_Life = GetUnitState(Abyss_BOSS, UNIT_STATE_LIFE)
            ClearAllMon()
            delayTimeRunFunc(Abyss_Start_New_Turn, 8)
        else
            --失败
            DefeatOfEveryOne()
        end
        return
    end
    ClearAllMon()
    --通关
    --深渊接入 --460 630
    if(Abyss_Cur_Lv >= #Abyss_Desc) then
        VictoryOfEveryOne()
        return
    end
    --下一关
    local content = "|cffffcc00成功击杀BOSS，即将进入下一关。|r"
    if(1 == Abyss_Cur_Lv) then
        content = "|cffffcc00福利关结束，准备迎接真正的挑战吧。|r"
    end
    Abyss_BOSS_Cur_Life = 0
    DisplayTextToAll(content, 6)
    damage_sort()
    delayTimeRunFunc(Abyss_Start_New_Turn, 8)
end

local function get_BOSS_Skill_Lv(NowLv)
    if(NowLv > 20) then
        return 20
    else
        return NowLv
    end
end

function Abyss_BOSS_AblLv()
    SetUnitAbilityLevel(Abyss_BOSS, GetId('N566'), get_BOSS_Skill_Lv(Abyss_Cur_Rank_Lv))
    SetUnitAbilityLevel(Abyss_BOSS, GetId('N567'), get_BOSS_Skill_Lv(Abyss_Cur_Rank_Lv))
    if(3 < Abyss_Cur_Rank_Lv) then
        SetUnitAbilityLevel(Abyss_BOSS, GetId('N562'), get_BOSS_Skill_Lv(Abyss_Cur_Rank_Lv - 3))
    end
    if(5 < Abyss_Cur_Rank_Lv) then
        SetUnitAbilityLevel(Abyss_BOSS, GetId('N563'), get_BOSS_Skill_Lv(Abyss_Cur_Rank_Lv - 5))
    end
    if(10 < Abyss_Cur_Rank_Lv) then
        SetUnitAbilityLevel(Abyss_BOSS, GetId('N565'), get_BOSS_Skill_Lv(Abyss_Cur_Rank_Lv - 10))
    end
    if(15 < Abyss_Cur_Rank_Lv) then
        SetUnitAbilityLevel(Abyss_BOSS, GetId('N564'), get_BOSS_Skill_Lv(Abyss_Cur_Rank_Lv - 15))
    end
    if(20 < Abyss_Cur_Rank_Lv) then
        SetUnitAbilityLevel(Abyss_BOSS, GetId('N568'), get_BOSS_Skill_Lv(Abyss_Cur_Rank_Lv - 20))
    end
end

local function Abyss_Boss_Birth_Handler()
    protect_time_falg = false
    SetUnitState( Abyss_BOSS, UNIT_STATE_MAX_LIFE, GetBOSSLife())
    SetUnitState( Abyss_BOSS, UNIT_STATE_LIFE, GetBOSSLife())
    SetUnitState( Abyss_BOSS, UNIT_STATE_MAX_MANA, GetBOSSMana())
    SetUnitState( Abyss_BOSS, UNIT_STATE_MANA, GetBOSSMana())
    UnitRemoveAbility(Abyss_BOSS, GetId('Avul'))
    Abyss_BOSS_AblLv()
    AddUnitAnimationProperties( Abyss_BOSS, "alternate", true )
    IssueImmediateOrder( Abyss_BOSS, "stop" )
    CreateDamageTrig(Abyss_BOSS, -1)
    Abyss_dur_timer = CreateTimer()
    Abyss_timer_dialog_dur = CreateTimerDialog(Abyss_dur_timer)
    TimerDialogSetTitle(Abyss_timer_dialog_dur, "限时击杀（第" .. Abyss_Cur_Rank_Lv .. "层）")
	TimerDialogDisplay(Abyss_timer_dialog_dur, true)
	TimerStart(Abyss_dur_timer, Abyss_Rank_Time, false, round_end)
end

local function Abyss_Boss_Birth_Start()
    UnitAddAbility(Abyss_BOSS, GetId("N561"))
    --SetUnitAnimation( Abyss_BOSS, "Morph" )
    delayTimeRunFunc(Abyss_Boss_Birth_Handler, 2)
end

local function Abyss_Boss_Birth_Drop()
    --SetUnitAnimation( Abyss_BOSS, "stand" )
    SetUnitAnimationByIndex( Abyss_BOSS, 4 )
    IssueImmediateOrder( Abyss_BOSS, "holdposition" )
    delayTimeRunFunc(Abyss_Boss_Birth_Start, 5.5)
end

function Abyss_Unit_Dead(killUnit, deadUnit )
    if(Abyss_BOSS ~= deadUnit or protect_time_falg) then
        return
    end
    local itemID = Abyss_Desc[Abyss_Cur_Lv][4]
    if(nil ~= itemID and "" ~= itemID) then
        CreateItem(GetId(itemID), GetUnitX(deadUnit), GetUnitY(deadUnit))
    end
    --如果是最后一关深渊巨龙
    if(Abyss_Cur_Lv == #Abyss_Desc) then
        protect_time_falg = true
        Abyss_Save_Player_Data()
        Abyss_Cur_Rank_Lv = Abyss_Cur_Rank_Lv + 1
        Abyss_BOSS = CreateUnitAtLoc(Player(11), GetId('ma99'), GetUnitLoc(deadUnit), GetUnitFacing(deadUnit))
        ShowUnit(deadUnit, false)
        RemoveGuardPosition(Abyss_BOSS)
        SetUnitUserData(Abyss_BOSS, GetUnitUserData(deadUnit))
        UnitAddAbility(Abyss_BOSS, GetId("N560"))
        IssueImmediateOrder( Abyss_BOSS, "holdposition" )
        delayTimeRunFunc(Abyss_Boss_Birth_Drop, 2)
        DestroyTimerDialog(Abyss_timer_dialog_dur)
        DisplayTextToAll("|cffffcc00成功击杀第" .. (Abyss_Cur_Rank_Lv - 1) .. "层巨龙！额外奖励30秒时间，巨龙正在重生.....|r", 5)
        --每次击杀奖励时间
        Abyss_Rank_Time = TimerGetRemaining(Abyss_dur_timer) + 30
        if(300 < Abyss_Rank_Time) then
            Abyss_Rank_Time = 300
        end
        DestroyTimer(Abyss_dur_timer)

        return
    end
    round_end()
end
--BOSS出现
local function StartHander2( )
    DestroyTimer(GetExpiredTimer())
    DestroyTimerDialog(Abyss_timer_dialog_comming)

    local arr = {}
    for i,v in pairs(Player_Index_Arr) do
        arr[#arr + 1] = v
    end
    local index = arr[GetRandomInt(1, #arr)]
    Abyss_Monster_Show(pos_arr_monster_start[index], index)

    Abyss_dur_timer = CreateTimer()
    Abyss_timer_dialog_dur = CreateTimerDialog(Abyss_dur_timer)
    local dialogName = "限时击杀"
    if(1 == Abyss_Cur_Lv) then
        dialogName = "结束时间"
    elseif(Abyss_Cur_Lv == #Abyss_Desc) then
        dialogName = "限时击杀（第" .. Abyss_Cur_Rank_Lv .. "层）"
    end
	TimerDialogSetTitle(Abyss_timer_dialog_dur, dialogName)
	TimerDialogDisplay(Abyss_timer_dialog_dur, true)
	TimerStart(Abyss_dur_timer, Abyss_Desc[Abyss_Cur_Lv][3], false, round_end)
end

local function StartFightMusicHandler_1()
    DestroyTimer(GetExpiredTimer())
    PlayMusic("BG_2.mp3")
end

local function StartFightMusic_1( )
    if(nil ~= Abyss_fight_music_timer_2) then
        return
    end
    StopMusic( true )
    local timer = CreateTimer()
    TimerStart(timer, 2, false, StartFightMusicHandler_1)
end

local function StartFightMusicHandler_2()
    DestroyTimer(GetExpiredTimer())
    PlayMusic("BG_3.mp3")
end

local function StartFightMusic_2( )
    StopMusic( true )
    local timer = CreateTimer()
    TimerStart(timer, 2, false, StartFightMusicHandler_2) 
end

local function TimeToPlayerMusic_2( )
    DestroyTimer(GetExpiredTimer())
    StartFightMusic_2()
    Abyss_fight_music_timer_2 = CreateTimer()
    TimerStart(Abyss_fight_music_timer_2, Abyss_fight_music_time_count_2, true, StartFightMusic_2)
    if(nil ~= Abyss_fight_music_timer_1) then
        DestroyTimer(Abyss_fight_music_timer_1)
        Abyss_fight_music_timer_1 = nil
    end
end

local function hideAllItem()
    local item
    for i, v in pairs(ItemLock_ALL) do
        for u, y in pairs(v) do
            if(nil ~= y and 0 < GetWidgetLife(y) and false == IsItemOwned(y)) then
                SetItemVisible(y, false)
                Abyss_All_item_Loc[#Abyss_All_item_Loc + 1] = {y, GetItemX(y), GetItemY(y)}
                --SetItemPosition(y, -4600, 4400)
            end
        end
    end
end

function StartHander1( )
    DestroyTimer(Abyss_timer_ready)
    DestroyTimerDialog(Abyss_timer_dialog_ready)
    
    --SetMapMusic("BG_3.mp3", false, 0)
    --SetMapMusic("BG_3.mp3", false, 1)
    StartFightMusic_1()
    if(nil ~= Abyss_ready_music_timer) then
        DestroyTimer(Abyss_ready_music_timer)
        Abyss_ready_music_timer = nil
    end
    Abyss_fight_music_timer_1 = CreateTimer()
    TimerStart(Abyss_fight_music_timer_1, Abyss_fight_music_time_count_1, true, StartFightMusic_1)

    --PlayThematicMusicEx( "Sound\\Music\\mp3Music\\HeroicVictory.mp3", 0 )
    local randomHero
    local Group
    --如果还没选择英雄自动随机
    for i, v in pairs(Player_Build_Unit) do
        if(0 < GetUnitAbilityLevel(v, GetId('J003'))) then

            local unitG = CreateGroup()
            GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
            local unit
            for _ in _loop_() do
                unit = FirstOfGroup(unitG)
                if (nil == unit) then
                    break
                end
                GroupRemoveUnit(unitG, unit)
                if(IsUnitType(unit, UNIT_TYPE_HERO) and IsUnitOwnedByPlayer(unit, GetOwningPlayer(v))) then 
                    if(-1 ~= IsInTable(GetUnitTypeId(unit), Limit_Hero)) then
                        for i, v in pairs(J003_Hero) do
                            if(GetUnitTypeId(unit) == GetUnitTypeId(v)) then
                                unit = nil
                            end
                        end
                    end
                    if(nil ~= unit) then
                        J003_Hero[GetPlayerId(GetOwningPlayer(v)) + 1] = unit
                        --如果随机的是德鲁伊将小熊放入J003_Hero数组中
                        if(nil ~= DeLuYi_XiongLingHuoBan[IsInTable(unit, Tower_ALL)] and GetUnitTypeId(unit) == GetId('H036') ) then
                            AddArrAny(J003_Temp, DeLuYi_XiongLingHuoBan[IsInTable(unit, Tower_ALL)])
                        end
                        break
                    end
                end
                if (nil == unit) then break end
            end
            GroupClear(unitG)
            DestroyGroup(unitG)
            UnitRemoveAbility(v, GetId("J003"))
        end
    end
    Abyss_ShowFightText()
    local timer = CreateTimer()
	Abyss_timer_dialog_comming = CreateTimerDialog(timer)
	TimerDialogSetTitle(Abyss_timer_dialog_comming, "BOSS即将到来")
	TimerDialogDisplay(Abyss_timer_dialog_comming, true)
    TimerStart(timer, 5, false, StartHander2)

    if(1 < Abyss_Cur_Lv) then
        --FogMaskEnableOn()
        --FogEnableOn()
        --local music_timer = CreateTimer()
        --TimerStart(music_timer, Abyss_Desc[Abyss_Cur_Lv][3] - 120, false, TimeToPlayerMusic_2)
    end
    
    --设置选定英雄可行走
    for i, v in pairs(J003_Hero) do
        japi.EXSetUnitMoveType( v, 0x02 )
        -- UnitRemoveAbility(v, GetId("A000"))
        UnitRemoveAbility(v, GetId("T033"))
        UnitAddAbility(v, GetId('P100'))
        UnitMakeAbilityPermanent( v, true, GetId("P100") )
        Abyss_Choose_Hero_Loc[i] = GetUnitLoc(v)
    end
    for i, v in pairs(J003_Temp) do
        japi.EXSetUnitMoveType( v, 0x02 )
    end

    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, unit)
        if(GetUnitTypeId(unit) ~= GetId('b116') and -1 == IsInTable(unit, J003_Hero) and -1 == IsInTable(unit, J003_Temp) and (
            IsUnitOwnedByPlayer(unit, Player(0)) or 
            IsUnitOwnedByPlayer(unit, Player(1)) or 
            IsUnitOwnedByPlayer(unit, Player(2)) or 
            IsUnitOwnedByPlayer(unit, Player(3)))) then 
            Abyss_All_unit_Loc[#Abyss_All_unit_Loc + 1] = {unit, GetUnitLoc(unit), GetPlayerId(GetOwningPlayer(unit))}
            ShowUnit(unit, false)
            SetUnitPosition(unit, -4600, 4400)
            SetUnitOwner( unit, Player(11), true )
        end
        if (nil == unit) then break end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    hideAllItem()
end



local function StartReadyMusicHandler()
    DestroyTimer(GetExpiredTimer())
    PlayMusic("BG_1.mp3")
end

local function StartReadyMusic( )
    StopMusic( true )
    local timer = CreateTimer()
    TimerStart(timer, 2, false, StartReadyMusicHandler)
end

function Abyss_Start_New_Turn()
    Abyss_Cur_Lv = Abyss_Cur_Lv + 1
    for i, v in pairs(Player_Build_Unit) do
        UnitAddAbility(v, GetId("J003"))
    end
    Reset_Fshop()
    Abyss_ShowReadyText()
    local durTime = 20
    DisplayTextToAll("|cffffcc00第" .. Abyss_Cur_Lv .. "关|r", 80)
    DisplayTextToAll("|cffEE7621" .. Abyss_Desc[Abyss_Cur_Lv][1] .. "|r", 80)
    DisplayTextToAll("|cffffcc00特点：|r", 80)
    DisplayTextToAll("|cFFF00000" .. Abyss_Desc[Abyss_Cur_Lv][2] .. "|r", 80)
    DisplayTextToAll("|cffffcc00所有玩家选取好出战英雄就会直接跳过准备阶段。|r", 40)
    DisplayTextToAll("|cffffcc00选取英雄方式：使用工人技能“解放英雄”。|r", 40)
    DisplayTextToAll("|cffffcc00只能上阵一个的英雄：骷髅王。|r", 40)
    --delayTimeRunFunc(StartHander1, 5)
    
    StartReadyMusic()
    Abyss_ready_music_timer = CreateTimer()
    TimerStart(Abyss_ready_music_timer, Abyss_ready_music_time_count, true, StartReadyMusic)

    Abyss_timer_ready = CreateTimer()
	Abyss_timer_dialog_ready = CreateTimerDialog(Abyss_timer_ready)
	TimerDialogSetTitle(Abyss_timer_dialog_ready, "准备时间")
	TimerDialogDisplay(Abyss_timer_dialog_ready, true)
    TimerStart(Abyss_timer_ready, Abyss_ready_time, false, StartHander1)
    Abyss_Damage = {0, 0, 0, 0}
    Abyss_Help_Count = {0, 0, 0, 0}
end

local function show_pro_text( imgURL )
    SetCineFilterTexture(imgURL)
    SetCineFilterBlendMode(BLEND_MODE_BLEND)
    SetCineFilterTexMapFlags(TEXMAP_FLAG_NONE)
    SetCineFilterStartUV(0, 0, 1, 1)
    SetCineFilterEndUV(0, 0, 1, 1)
    SetCineFilterStartColor(PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(100))
    SetCineFilterEndColor(PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(100))
    SetCineFilterDuration(10)
    DisplayCineFilter(true)
end

function Abyss_ShowReadyText()
    show_pro_text("Abyss_img_zb.blp")
    Play_Sound("Sound\\Interface\\GoodJob.wav", 5)
end

function Abyss_ShowFightText()
    show_pro_text("Abyss_img_st.blp")
    Play_Sound("Sound\\Interface\\ArrangedTeamInvitation.wav", 5)
end

function Abyss_HideText()
    DisplayCineFilter(false)
end


local function Abyss_Save_Player_One_Data(playerIndex)
    if(0 == playerIndex) then
        Jglobals.abyssNew0 = Abyss_Cur_Rank_Lv
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 31 )
    elseif(1 == playerIndex) then
        Jglobals.abyssNew1 = Abyss_Cur_Rank_Lv
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 32 )
    elseif(2 == playerIndex) then
        Jglobals.abyssNew2 = Abyss_Cur_Rank_Lv
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 33 )
    elseif(3 == playerIndex) then
        Jglobals.abyssNew3 = Abyss_Cur_Rank_Lv
        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 34 )
    end
end

function Abyss_Save_Player_Data()
    for i, v in pairs(Player_Index_Arr) do
        Abyss_Save_Player_One_Data(v)
    end
end