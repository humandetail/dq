A050_Timers = {}
A050_Loc = {}
function A050_Action(skillTarLoc)
    local skillunit = GetTriggerUnit()
    local index = IsInTable(skillunit, Tower_ALL)
    local skillLoc = A050_Loc[index]
    if(nil ~= skillLoc) then
        RemoveLocation(skillLoc)
    end
    A050_Loc[index] = skillTarLoc
    local timer = A050_Timers[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.1, false, A050_time_end)
    A050_Timers[index] = timer
end

function A050_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A050_Timers)
    local skillLoc = A050_Loc[index]
    local skillunit = Tower_ALL[index]
    if(nil == skillunit) then
        DestroyTimer(timer)
        return
    end
    SetUnitPositionLoc(skillunit, skillLoc)
    if(true == TxShow) then
        if(GetUnitTypeId(unit) == GetId('G092')) then
            CreateEffByUnit("Hero_Prophet_N1S_R_Source.mdx", skillunit, "origin", 3)
        end
        CreateEffByUnit("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportCaster.mdl", skillunit, "origin", 1.0)
    end
    DestroyTimer(timer)
    A050_Timers[index] = nil
end
--能量圈闪烁代码暂住于此 
function J002_Action(skillTarLoc)
    local skillunit = GetTriggerUnit()
    SetUnitPositionLoc(skillunit, skillTarLoc)
    if(true == TxShow) then
        CreateEffByUnit("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportCaster.mdl", skillunit, "origin", 1.0)
    end

    --DisplayTextToForce(GetPlayersAll(),"坐标"..GetUnitX(skillunit).."skillunit"..GetUnitY(skillunit))
end


local SellGold = {0,0,0,0}

local function SellItem(playerID)
    local item = GetEnumItem()
    local playerIndex = playerID + 1
    local number = 0

    if(nil ~= item and 0 < GetWidgetLife(item) and false == IsItemOwned(item)) then
        --and -1 ~= IsInTable(item, ItemLock_ALL[playerIndex]) 
        local flag = true
        for i, arr in pairs(ItemLock_ALL) do
            if i ~= playerIndex and -1 ~= IsInTable(item, ItemLock_ALL[i]) then
                flag = false
                break
            end
        end
      --  Player_Index_Arr
        if flag then
            number = math.ceil(Get_ItemData_By_ID(GetItemTypeId(item), "goldcost")/2)
            RemoveItem(item)
            SellGold[playerIndex] = number + SellGold[playerIndex]
        end
    end
end

local function CLearItem_0()
    SellItem(0)
end

local function CLearItem_1()
    SellItem(1)
end

local function CLearItem_2()
    SellItem(2)
end

local function CLearItem_3()
    SellItem(3)
end

local FunArr = {CLearItem_0,CLearItem_1,CLearItem_2,CLearItem_3}

function J099_Action(unit,skillTarLoc)

    local player = GetOwningPlayer(unit)
    local playerIndex = GetPlayerId(player) + 1

    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local Range = 600
    local range_harf = Range / 2

    SellGold[playerIndex] = 0
    local rect = Rect(loc_x - range_harf, loc_y - range_harf, loc_x + range_harf, loc_y + range_harf)
    EnumItemsInRect(rect, nil, FunArr[playerIndex])
    RemoveRect(rect)

    local number = SellGold[playerIndex]
    if number > 0 then
        SetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + number)
        DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您一键出售获得了|r".."|cffffcc00"..number.."金币。|r")
    end

--[[     local item
    local number = 0
    for i, item in pairs(ItemLock_ALL[playerIndex]) do
        if(nil ~= item and 0 < GetWidgetLife(item) and false == IsItemOwned(item)) and 5 > GetItemLevel(item) then
            number = number + math.ceil(Get_ItemData_By_ID(GetItemTypeId(item), "goldcost")/2)
            RemoveItem(item)
            --DisplayTextToForce(GetPlayersAll(),number)
        end
    end
    SetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + number)
    DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您一键出售获得了|r".."|cffffcc00"..number.."金币。|r") ]]
--[[     print_test(loc_x)
    print_test(loc_y) ]]
end