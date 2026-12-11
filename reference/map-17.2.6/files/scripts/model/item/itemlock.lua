local ItemLock_Player_0 = {}
local ItemLock_Player_1 = {}
local ItemLock_Player_2 = {}
local ItemLock_Player_3 = {}

ItemLock_ALL = {ItemLock_Player_0, ItemLock_Player_1, ItemLock_Player_2, ItemLock_Player_3}

local function CheckHasItem(item)
    local index = IsInTable(item, ItemLock_Player_0)
    if(-1 ~= index) then
        return 1
    end
    index = IsInTable(item, ItemLock_Player_1)
    if(-1 ~= index) then
        return 2
    end
    index = IsInTable(item, ItemLock_Player_2)
    if(-1 ~= index) then
        return 3
    end
    index = IsInTable(item, ItemLock_Player_3)
    if(-1 ~= index) then
        return 4
    end
    return -1
end

--可以丢弃但是不能交换的物品
local BanTradeItem = {GetId('i284'),GetId('i285'), GetId('i350'), GetId('i351'), GetId('i352'), GetId('i353'), GetId('i354'), GetId('i355'), GetId('i356'),GetId('i286'),GetId('i287'),GetId('i292'),GetId('i297'),GetId('i298'),GetId('i299')}

function AnyUnitPickUp( unit, item)
    local player = GetOwningPlayer(unit)
    local itemList
    if(Player(0) == player) then
        itemList = ItemLock_Player_0
    elseif(Player(1) == player) then
        itemList = ItemLock_Player_1
    elseif(Player(2) == player) then
        itemList = ItemLock_Player_2
    elseif(Player(3) == player) then
        itemList = ItemLock_Player_3
    else
        DisplayTextToAll("请截图发送至群管理（1218）", 1)
        return false  
    end
    local playerIndex = CheckHasItem(item)
    local worker = Player_Build_Unit[playerIndex]
    if(-1 == playerIndex) then
        AddArrAny(itemList, item)
        return true
    end
    local tempList = ItemLock_ALL[playerIndex]
    if(tempList == itemList) then
        return true
    end
    
    if(0 < GetUnitAbilityLevel(worker, GetId('B062')) or 0 < GetUnitAbilityLevel(worker, GetId('B160'))) then
        DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00该物品属于" .. GetPlayerNameStr(Player(playerIndex - 1)) .. "|r")
        return false
    end

    if(-1 ~= IsInTable(GetItemTypeId(item), BanTradeItem)) then
        DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00该类物品无法交易|r")
        return false
    end

    local index = IsInTable(item, tempList)
    tempList[index] = nil
    itemList[index] = item
    return true
end