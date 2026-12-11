function J006_Action()
    local arr = {}
    local addMoney = 40
    local money_mul = 40
    local player
    local playerID

    for i, v in pairs(Player_Build_Unit) do
        if(nil ~= v and (0 < GetUnitAbilityLevel(v, GetId('J006')) or 0 < GetUnitAbilityLevel(v, GetId('J005')))) then
            arr[#arr + 1] = v
        end
    end
    if(0 == #arr) then
        if(nil ~= Auto_Gold_Timer) then
            DestroyTimer(Auto_Gold_Timer)
            Auto_Gold_Timer = nil
        end
        return
    end
    for i, unit in pairs(arr) do
        player = GetOwningPlayer(unit)
        playerID = GetPlayerId(player)
        --福利增幅
        if CheckPlayerHasShopItem(playerID, "BOXITEM014") then
            money_mul = 60
        else
            money_mul = 40
        end
        
        if(0 < cur_monLv) then
            addMoney = cur_monLv * money_mul
        else
            addMoney = money_mul
        end
        local content = ""
        local scale = 1
        --暴击
        local flag = 2 + math.floor((GetRandomInt(1, 10))) * 0.1
        addMoney = math.floor( addMoney * flag ) 
        content = "（暴击x" .. math.floor(flag * 100) .. "%）"
        scale = flag
        SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + addMoney)
        CreateEffAtLoc("Abilities\\Spells\\Other\\Transmute\\PileofGold.mdl", GetUnitLoc(unit), 1, scale)
        --DisplayTimedTextToPlayer( player, 0, 0, 4, "|cffffcc00领取福利获得金币： " .. addMoney .. "|r" .. "|cffEE0000" .. content .. "|r")
        if(0 < GetUnitAbilityLevel(unit, GetId('B081'))) then
            DisplayTextToAll("|cffffcc00自动发放福利金币给|r" .. GetPlayerNameStr(player) .."|cffffcc00： " .. addMoney .. "|r" .. "|cffEE0000" .. content .. "|r|cffEE7621[刀圈助手]|r", 8)
        else
            DisplayTextToAll(GetPlayerNameStr(player) .. "|cffffcc00领取福利获得金币： " .. addMoney .. "|r" .. "|cffEE0000" .. content .. "|r", 4)
        end
    end
end