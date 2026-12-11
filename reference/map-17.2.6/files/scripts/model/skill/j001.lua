function J001_Action()
    local unit = GetTriggerUnit()
    local player = GetOwningPlayer(unit)
    local playerID = GetPlayerId(player)
    local addMoney = 40
    local money_mul = 40

    --福利增幅
    if CheckPlayerHasShopItem(playerID, "BOXITEM014") then
        money_mul = 60
    end
    
    if(0 < cur_monLv) then
        addMoney = cur_monLv * money_mul
    else
        addMoney = money_mul
    end
    local content = ""
    local scale = 1
    --暴击
    local flag = 1 + math.floor((GetRandomInt(1, 20))) * 0.1
    local desc = ""
    if(CheckVIPOpenShare()) then
        if(1.5 > flag) then
            flag = 1.5
        end
        desc = "[受到队友刀圈助手暴击Buff加成]"
    end
    
    addMoney = math.floor( addMoney * flag ) 
    content = "（暴击x" .. math.floor(flag * 100) .. "%）"
    if(1 == flag) then
        content = ""
    end
    scale = flag
    SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + addMoney)
    CreateEffAtLoc("Abilities\\Spells\\Other\\Transmute\\PileofGold.mdl", GetUnitLoc(unit), 1, scale)
    --DisplayTimedTextToPlayer( player, 0, 0, 4, "|cffffcc00领取福利获得金币： " .. addMoney .. "|r" .. "|cffEE0000" .. content .. "|r")
    DisplayTextToAll(GetPlayerNameStr(player) .. "|cffffcc00领取福利获得金币： " .. addMoney .. "|r" .. "|cffEE0000" .. content .. "|r" .. "|cffEE7621" .. desc .. "|r", 4)
end