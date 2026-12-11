

local japi = require "jass.japi"
local TaskReward_Items = {
    {"i402"},
    {"i002"},
    {"i178"},
    {"i258"},
    {"i278"}
}


local function TaskReward_Get()
    local playerID = Jglobals.Task_Reward_PlayerID
    local itemID = Jglobals.Task_Reward_ItemID
    if 0 == itemID then
        return
    end
    local worker = Player_Build_Unit[playerID + 1]
    UnitAddItem( worker, CreateItem(itemID, GetUnitX(worker), GetUnitY(worker)))
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 0 )
end

local function AddReward(itemStr, index)
    if nil == itemStr or "" == itemStr then
        return
    end
    local itemIDArr = Split(itemStr, "*")
    for i, itemID in pairs(itemIDArr) do
        if 4 == string.len(itemID) then
            AddArrAny( TaskReward_Items[index], itemID )
        end
    end
end

function TaskReward_Init()
    local trig = CreateTrigger()
	TriggerRegisterPlayerStateEvent(trig, Player(11), PLAYER_STATE_RESOURCE_GOLD, EQUAL, 402 )
    TriggerAddAction(trig, TaskReward_Get)
    --DisplayTextToAll(Jglobals.Task_Reward_15, 5)
    
    AddReward(Jglobals.Task_Reward_15, 2)
    AddReward(Jglobals.Task_Reward_25, 3)
    AddReward(Jglobals.Task_Reward_35, 4)

    for i, v in pairs(TaskReward_Items) do
        SaveInteger(Jglobals.HSTB, Jglobals.TB_REWARD_ITEM_0, i - 1, GetId(v[GetRandomInt(1, #v)]))
        SaveInteger(Jglobals.HSTB, Jglobals.TB_REWARD_ITEM_1, i - 1, GetId(v[GetRandomInt(1, #v)]))
        SaveInteger(Jglobals.HSTB, Jglobals.TB_REWARD_ITEM_2, i - 1, GetId(v[GetRandomInt(1, #v)]))
        SaveInteger(Jglobals.HSTB, Jglobals.TB_REWARD_ITEM_3, i - 1, GetId(v[GetRandomInt(1, #v)]))
    end
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 400 )
end

function TaskReward_Item_Show(cur_monLv)
    local index = 0
    if 1 == cur_monLv then
        index = 0
    elseif 5 == cur_monLv then
        index = 1
    elseif 15 == cur_monLv then
        index = 2
    elseif 25 == cur_monLv then
        index = 3
    elseif 35 == cur_monLv then
        index = 4
    else
        return
    end
    SaveInteger(Jglobals.HSTB, Jglobals.TB_REWARD_SHOW, 0, index)
    local playerType
    for i, v in pairs(Player_Index_Arr) do
        playerType = v + Jglobals.TB_REWARD_ITEM_0
        SaveInteger(Jglobals.HSTB, playerType, 10 + index, 1)
    end
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 403 )
end

function TaskReward_Item_Get(cur_monLv)
    local index = 0
    if 5 == cur_monLv then
        index = 0
    elseif 15 == cur_monLv then
        index = 1
    elseif 25 == cur_monLv then
        index = 2
    elseif 35 == cur_monLv then
        index = 3
    elseif 45 == cur_monLv then
        index = 4
    else
        return
    end
    SaveInteger(Jglobals.HSTB, Jglobals.TB_REWARD_GET, 0, index)
    local playerType
    for i, v in pairs(Player_Index_Arr) do
        playerType = v + Jglobals.TB_REWARD_ITEM_0
        SaveInteger(Jglobals.HSTB, playerType, 10 + index, 2)
    end
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 404 )
end