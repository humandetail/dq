function y005_Action(unit)
    local player = GetOwningPlayer(unit)
    local openNum = DZAPI_GetPlayerOpenGiftNum(player)
    local openBestNum = 0
    if(false == DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("哥布林杀手")))) then
        if(10 > openNum) then
            openBestNum = 2
        elseif(20 > openNum) then
            openBestNum = 4
        elseif(30 > openNum) then
            openBestNum = 6
        elseif(40 > openNum) then --大概10局
            openBestNum = 8
        elseif(50 > openNum) then
            openBestNum = 12
        elseif(60 > openNum) then
            openBestNum = 14
        elseif(70 > openNum) then
            openBestNum = 15
        elseif(80 > openNum) then
            openBestNum = 16
        else
            openBestNum = 50
        end
        DZAPI_OpenGiftNum_Update(player)
    end
    local randomNum = GetRandomInt(1, 100)
    if(openBestNum > randomNum) then
        --稀有皮肤
        DZAPI_OpenGiftNum_Reset(player)
        DZAPI_Score_Buy_Forever_item(player, 0, Get_Model_Upgrade("哥布林杀手"))
        DisplayTimedTextToPlayer( player, 0, 0, 5, "|cffffcc00恭喜！！您打开圣诞袜获得限定皮肤：|r|cffEE7621哥布林杀手[鱼人夜行者]|r" )
        DisplayTextToAll("|cffffcc00恭喜玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00打开圣诞袜获得稀有物品：|r|cffEE7621哥布林杀手[鱼人夜行者]|r", 5)
    else
        --积分或者皮肤碎片
        local addNum
        if(50 > GetRandomInt(1, 100)) then
            addNum = GetRandomInt(2, 4)
            DZAPI_Update_Skin_Piece(player, addNum)
            DisplayTimedTextToPlayer( player, 0, 0, 5, "|cffffcc00您打开圣诞袜获得：" .. addNum .. "个皮肤碎片|r" )
        else
            addNum = GetRandomInt(8, 16)
            DZAPI_SCROE_UPDATE(player, addNum)
            DisplayTimedTextToPlayer( player, 0, 0, 5, "|cffffcc00您打开圣诞袜获得：" .. addNum .. "点积分|r" )
        end
    end
end