function y009_Action(unit) 
    local player = GetOwningPlayer(unit)
    local openNum = DZAPI_GetPlayerOpenGiftNum(player)
    local openBestNum = 0
    local hasNo = {}
    if(false == DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("犬夜叉")))) then
        AddArrAny(hasNo, {"犬夜叉", "犬夜叉", "流浪剑客"})
    end
    if(false == DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("桔梗")))) then 
        AddArrAny(hasNo, {"桔梗", "桔梗", "美杜莎"})
    end
    if(false == DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("黑曜御灵者")))) then 
        AddArrAny(hasNo, {"黑曜御灵者", "黑曜御灵者", "殁境神蚀者"})
    end
    if(false == DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("冰晶凤凰")))) then
        AddArrAny(hasNo, {"冰晶凤凰", "冰晶凤凰", "凤凰"})
    end
    if(false == DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("七夕称号")))) then 
        AddArrAny(hasNo, {"七夕称号", "天作之合", "工人"})
    end
    --超稀有
    if(0 == GetArrRealLen(hasNo)) then
        if(false == DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("拍拍拳师")))) then 
            AddArrAny(hasNo, {"拍拍拳师", "拍拍拳师", "熊战士"})
        end
        if(false == DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("炎雷闪魄")))) then 
            AddArrAny(hasNo, {"炎雷闪魄", "炎雷闪魄", "闪电幽魂"})
        end
        if(false == DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("新春快乐")))) then 
            AddArrAny(hasNo, {"新春快乐", "新春快乐", "工人"})
        end
    end
    if(0 < GetArrRealLen(hasNo)) then
        if(2 > openNum) then
            openBestNum = 1
        elseif(3 > openNum) then
            openBestNum = 2
        elseif(4 > openNum) then 
            openBestNum = 3
        elseif(5 > openNum) then
            openBestNum = 4
        elseif(6 > openNum) then--大概1局
            openBestNum = 5
        elseif(7 > openNum) then
            openBestNum = 6
        elseif(8 > openNum) then
            openBestNum = 7
        elseif(9 > openNum) then
            openBestNum = 8
        elseif(10 > openNum) then
            openBestNum = 9
        elseif(11 > openNum) then--大概2局
            openBestNum = 10
        elseif(12 > openNum) then
            openBestNum = 11
        elseif(13 > openNum) then
            openBestNum = 12
        else
            openBestNum = 50
        end
        DZAPI_OpenGiftNum_Update(player)
    end
    local randomNum = GetRandomInt(1, 100)
    if(openBestNum > randomNum and 0 ~= GetArrRealLen(hasNo)) then
        --稀有皮肤
        local randomArr = hasNo[GetRandomInt(1, #hasNo)]
        local skinKey = randomArr[1]
        local skinName = randomArr[2]
        local heroName = randomArr[3]
        DZAPI_OpenGiftNum_Reset(player)
        DZAPI_Score_Buy_Forever_item(player, 0, Get_Model_Upgrade(skinKey))
        -- if(skinName == "斯温1" ) then
        --     skinName = "蚩尤"
        -- end
        DisplayTimedTextToPlayer( player, 0, 0, 5, "|cffffcc00恭喜您！！打开新年礼盒获得稀有物品：|r|cffEE7621" .. skinName .. "[" .. heroName .. "]|r" )
        DisplayTextToAll("|cffffcc00恭喜玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00打开新年礼盒获得稀有物品：|r|cffEE7621" .. skinName .. "[" .. heroName .. "]|r", 5)
    else
        --积分或者皮肤碎片
        local addNum
        if(50 > GetRandomInt(1, 100)) then
            addNum = GetRandomInt(1, 4)
            DZAPI_Update_Skin_Piece(player, addNum)
            DisplayTimedTextToPlayer( player, 0, 0, 5, "|cffffcc00您打开新年礼盒获得：" .. addNum .. "个皮肤碎片|r" )
        else
            addNum = GetRandomInt(4, 13)
            DZAPI_SCROE_UPDATE(player, addNum)
            DisplayTimedTextToPlayer( player, 0, 0, 5, "|cffffcc00您打开新年礼盒获得：" .. addNum .. "点积分|r" )
        end
    end
end