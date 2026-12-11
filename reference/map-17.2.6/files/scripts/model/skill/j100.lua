--透支挑战的难度值 和 下一阶段的难度值
local Monster_Addition_Arr = {1,1,1,1}
local New_Monster_Addition_Arr = {1,1,1,1}
--金币伤害系数
local Money_Addition_Arr = {1,1,1,1}
--增加的护甲值 和 下一阶段的护甲值
local Monster_HuJia_Add_Arr = {0,0,0,0}
local New_Monster_HuJia_Add_Arr = {0,0,0,0}
--减伤等级 和 下一阶段的减伤等级
local Monster_Damage_Reduce_Arr = {0,0,0,0}
local New_Monster_Damage_Reduce_Arr = {0,0,0,0}
--每级减伤技能的减伤系数
J100_Damage_Phy = 3.25
J100_Damage_Magic = 2.8
J100_Damage_Other = 3.15

J100_TouZhiDian_Arr = {0,0,0,0}

J100_One_Arr = {1,1,1,1}
local tz_limit = 30
local function TZ_Add()
    local player = GetTriggerPlayer()
    local playerIndex = GetPlayerId(player) + 1
    local oneTZ = J100_One_Arr[playerIndex]
    oneTZ = oneTZ + 1
    if oneTZ > 5 then
        oneTZ = 5 
        print_player(playerIndex - 1, SetTextColor("您设定的每次透支的层数已到达最大层(5层)", 0))
    else
        J100_One_Arr[playerIndex] = oneTZ
        print_player(playerIndex - 1, SetTextColor("您的每次透支的层数已设定为"..oneTZ.."层", 0))
    end
end

local function TZ_JianShao()
    local player = GetTriggerPlayer()
    local playerIndex = GetPlayerId(player) + 1
    local oneTZ = J100_One_Arr[playerIndex]
    oneTZ = oneTZ - 1
    if oneTZ < 1 then
        oneTZ = 1 
        print_player(playerIndex - 1, SetTextColor("您设定的每次透支的层数已到达最小层(1层)", 0))
    else
        J100_One_Arr[playerIndex] = oneTZ
        print_player(playerIndex - 1, SetTextColor("您的每次透支的层数已设定为"..oneTZ.."层", 0))
    end
end

function J100_Init()
    local trig = CreateTrigger()
	TriggerRegisterPlayerChatEvent(trig, Player(0), "-TZ++", true)
	TriggerRegisterPlayerChatEvent(trig, Player(1), "-TZ++", true)
	TriggerRegisterPlayerChatEvent(trig, Player(2), "-TZ++", true)
	TriggerRegisterPlayerChatEvent(trig, Player(3), "-TZ++", true)
	TriggerAddCondition(trig, Condition(TZ_Add))

    trig = CreateTrigger()
	TriggerRegisterPlayerChatEvent(trig, Player(0), "-TZ--", true)
	TriggerRegisterPlayerChatEvent(trig, Player(1), "-TZ--", true)
	TriggerRegisterPlayerChatEvent(trig, Player(2), "-TZ--", true)
	TriggerRegisterPlayerChatEvent(trig, Player(3), "-TZ--", true)
	TriggerAddCondition(trig, Condition(TZ_JianShao))
end

function J100_Change(player)
    local playerID = GetPlayerId(player)
    local ArrIndex
    if 5 == GAME_ENDLESS_TYPE then
        ArrIndex = Find_Double_Modle_num(playerID)
        if 1 == ArrIndex then
            playerID = 0
        elseif 2 == ArrIndex then
            playerID = 2
        end
    end
    local unit = Player_Build_Box[playerID + 1]
    if(Is_Match_Mode == 0 and IsDebug == false and DZAPI_GetPlayerLv(player) * 2 <= J100_TouZhiDian_Arr[playerID + 1]) and 5 ~= GAME_ENDLESS_TYPE then
        DisplayTimedTextToPlayer( player, 0, 0, 2, "|cffffcc00透支点数最高为您的地图等级x2！|r")
        return
    end
    if 0 == J100_TouZhiDian_Arr[playerID + 1] then
        DisplayTimedTextToPlayer( player, 0, 0, 2, "|cffffcc00透支可以让怪物变强，同时对金币的伤害加成也会提高，请谨慎使用。|r")
    elseif 4 == J100_TouZhiDian_Arr[playerID + 1] then
        DisplayTimedTextToPlayer( player, 0, 0, 2, "|cffffcc00别透支太多，小心炸圈！|r")
    elseif 8 == J100_TouZhiDian_Arr[playerID + 1] then
        DisplayTimedTextToPlayer( player, 0, 0, 2, "|cffffcc00友情提示，你现在在炸圈的边缘徘徊！|r")
    elseif 12 == J100_TouZhiDian_Arr[playerID + 1] then
        DisplayTimedTextToPlayer( player, 0, 0, 2, "|cffffcc00差不多得了哈，还透，炸圈别骂我！！！|r")
    elseif 17 == J100_TouZhiDian_Arr[playerID + 1] then
        DisplayTimedTextToPlayer( player, 0, 0, 2, "|cffffcc00这圈炸定了，我先跑了。。。|r")
    end
    --透支点数 最多25点
    if(J100_TouZhiDian_Arr[playerID + 1] >= tz_limit) then
        CreateTextTagByUnit("透支点已达上限", 0.025, unit)
        UnitRemoveAbility(Player_Build_Box[playerID + 1], GetId("J100"))
        UnitRemoveAbility(Player_Build_Box[playerID + 1], GetId("J101"))
        if 5 == GAME_ENDLESS_TYPE then
            for i,v in pairs(Player_Index_Arr_Double[ArrIndex]) do
                UnitRemoveAbility(Player_Build_Box[v + 1], GetId("J100"))
                UnitRemoveAbility(Player_Build_Box[v + 1], GetId("J101"))
            end
        end
        return
    end
    local TZD = J100_One_Arr[playerID + 1]
    local MaxTZD = tz_limit - J100_TouZhiDian_Arr[playerID + 1]
    if TZD > MaxTZD then
        TZD = MaxTZD
    end
    J100_TouZhiDian_Arr[playerID + 1] = J100_TouZhiDian_Arr[playerID + 1] + TZD
    if(J100_TouZhiDian_Arr[playerID + 1] > tz_limit) then
        J100_TouZhiDian_Arr[playerID + 1] = tz_limit
    end
    --血量
    New_Monster_Addition_Arr[playerID + 1] = New_Monster_Addition_Arr[playerID + 1] + 0.2 * TZD
    --金币伤害
    Money_Addition_Arr[playerID + 1] = Money_Addition_Arr[playerID + 1] + 0.08 * TZD
    --减伤等级
    New_Monster_Damage_Reduce_Arr[playerID + 1] = New_Monster_Damage_Reduce_Arr[playerID + 1] + TZD
    if(New_Monster_Damage_Reduce_Arr[playerID + 1] > 33) then
        New_Monster_Damage_Reduce_Arr[playerID + 1] = 33
    end
    --护甲
    New_Monster_HuJia_Add_Arr[playerID + 1] = New_Monster_HuJia_Add_Arr[playerID + 1] + 0.02 * TZD
--[[     if(New_Monster_HuJia_Add_Arr[playerID + 1] > 0.4) then
        New_Monster_HuJia_Add_Arr[playerID + 1] = 0.4
    end  ]]
    OverdraftShow(playerID, TZD)
    CreateTextTagByUnit("透支点 + " .. TZD, 0.025, unit)
end

function J100_Action(unit)
    J100_Change(GetOwningPlayer(unit)) 
end

function J100_Add()
    local playerID
    for i,v in pairs(Player_Build_Box) do
        playerID = GetPlayerId(GetOwningPlayer(v))
        if(J100_TouZhiDian_Arr[playerID + 1] < tz_limit) then
            UnitRemoveAbility( v, GetId("J101"))
            UnitAddAbility(v,GetId("J100"))
            UnitMakeAbilityPermanent( v, true, GetId("J100") )
        end
    end
end

function J100_Remove()
    for x = 1, 4, 1 do
        Monster_Addition_Arr[x] = New_Monster_Addition_Arr[x]
        Monster_Damage_Reduce_Arr[x] = New_Monster_Damage_Reduce_Arr[x]
        Monster_HuJia_Add_Arr[x] = New_Monster_HuJia_Add_Arr[x]
    end
    local playerID
    for i,v in pairs(Player_Build_Box) do
        playerID = GetPlayerId(GetOwningPlayer(v))
        if(J100_TouZhiDian_Arr[playerID + 1] < tz_limit) then
            UnitRemoveAbility( v, GetId("J100"))
            UnitAddAbility(v,GetId("J101"))
            UnitMakeAbilityPermanent( v, true, GetId("J101") )
        end
    end
end

--重置
function J100_Reset_Monster_Addition()
    Monster_Addition_Arr = {1,1,1,1}
    Money_Addition_Arr = {1,1,1,1}
    New_Monster_Addition_Arr = {1,1,1,1}
    Monster_Damage_Reduce_Arr = {0,0,0,0}
    New_Monster_Damage_Reduce_Arr = {0,0,0,0}
    Monster_HuJia_Add_Arr = {0,0,0,0}
    New_Monster_HuJia_Add_Arr = {0,0,0,0}
    for i,v in pairs(Player_Build_Box) do
        UnitRemoveAbility( v, GetId("J100"))
        UnitRemoveAbility( v, GetId("J101"))
    end
    OverdraftHideAll()
end

function J100_Get_Monster_Addition(index)
    local num = index
    if 5 == GAME_ENDLESS_TYPE then
        local ArrIndex = Find_Double_Modle_num(num-1)
        if 1 == ArrIndex then
            num = 1
        elseif 2 == ArrIndex then
            num = 3
        end
    end
    return Monster_Addition_Arr[num]
end

function J100_Get_Money_Addition(index)
    local num = index
    if 5 == GAME_ENDLESS_TYPE then
        local ArrIndex = Find_Double_Modle_num(num-1)
        if 1 == ArrIndex then
            num = 1
        elseif 2 == ArrIndex then
            num = 3
        end
    end
    return Money_Addition_Arr[num]
end

function J100_Get_Monster_Damage_Reduce(index)
    local num = index
    if 5 == GAME_ENDLESS_TYPE then
        local ArrIndex = Find_Double_Modle_num(num-1)
        if 1 == ArrIndex then
            num = 1
        elseif 2 == ArrIndex then
            num = 3
        end
    end
    return Monster_Damage_Reduce_Arr[num]
end

function J100_Get_Monster_HuJia_Add(index)
    local num = index
    if 5 == GAME_ENDLESS_TYPE then
        local ArrIndex = Find_Double_Modle_num(num-1)
        if 1 == ArrIndex then
            num = 1
        elseif 2 == ArrIndex then
            num = 3
        end
    end
    return Monster_HuJia_Add_Arr[num]
end
--双人模式获得对应的透支点数
function J100Double_Get_TouZhiDian(index)
    local num = index
    if 5 == GAME_ENDLESS_TYPE then
        local ArrIndex = Find_Double_Modle_num(num-1)
        if 1 == ArrIndex then
            num = 1
        elseif 2 == ArrIndex then
            num = 3
        end
    end
    return J100_TouZhiDian_Arr[num]
end

function J100_Get_Team_TouZhiDian()
    local team_J100_TouZhiDian = 0
    local number = 0
    for i,v in pairs(Player_Index_Arr_Lock) do
        team_J100_TouZhiDian = team_J100_TouZhiDian + J100_TouZhiDian_Arr[v + 1]
        number = number + 1
    end
    if (number > 0) then
        team_J100_TouZhiDian = math.floor(team_J100_TouZhiDian/number)
        -- body
    end
    if(team_J100_TouZhiDian > tz_limit) then
        team_J100_TouZhiDian = tz_limit
    end
    return team_J100_TouZhiDian
end
