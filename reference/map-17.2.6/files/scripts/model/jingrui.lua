JingRui = {}

--[id] = {名称，解锁难度， 描述}
JingRui.JRItems = {
    [1] = {"力量手套", 1, "初始力量+1"},
    [2] = {"敏捷便鞋", 1, "初始敏捷+1"},
    [3] = {"智力斗篷", 1, "初始智力+1"},
    [4] = {"压制之刃", 1, "物理伤害+1%"},
    [5] = {"神圣指环", 1, "神圣伤害+1%"},
    [6] = {"凝魂之露", 1, "法术伤害+1%"},

    [7] = {"力量腰带", 2, "初始力量+2"},
    [8] = {"精灵布带", 2, "初始敏捷+2"},
    [9] = {"法师长袍", 2, "初始智力+2"},
    [10] = {"圆环", 2, "全属性+2"},
    [11] = {"枯萎宝石", 2, "物理暴击伤害+5%"},
    [12] = {"淬毒宝石", 2, "法术暴击伤害+5%"},

    [13] = {"食人魔巨斧", 3, "初始力量+3"},
    [14] = {"欢欣之刃", 3, "初始敏捷+3"},
    [15] = {"魔力法杖", 3, "初始智力+3"},
    [16] = {"加速手套", 3, "攻速+5%"},
    [17] = {"短棍", 3, "物理暴击+2%"},
    [18] = {"贤者面罩", 3, "法术暴击+2%"},
    
    [19] = {"攻击之爪", 4, "初始力量+4"},
    [20] = {"敏捷手套", 4, "初始敏捷+4"},
    [21] = {"知识之书", 4, "初始智力+4"},
    [22] = {"阔剑", 4, "物理伤害+2%"},
    [23] = {"标枪", 4, "神圣伤害+2%"},
    [24] = {"魔力杖", 4, "法术伤害+2%"},
    
    [25] = {"力量指环", 5, "初始力量+5"},
    [26] = {"速度之靴", 5, "初始敏捷+5"},
    [27] = {"巫毒面具", 5, "初始智力+5"},
    [28] = {"仙灵之火", 5, "攻击力+20"},
    [29] = {"暗影护符", 5, "物理穿透+2%"},
    [30] = {"幽魂权杖", 5, "法术穿透+2%"},

    [31] = {"能量之球", 6, "初始力量+6"},
    [32] = {"活力之球", 6, "初始敏捷+6"},
    [33] = {"精气之球", 6, "初始智力+6"},
    [34] = {"王冠", 6, "全属性+6"},
    [35] = {"振奋宝石", 6, "物理暴击伤害+5%"},
    [36] = {"极限法球", 6, "法术暴击伤害+5%"},
    
    [37] = {"恶魔刀锋", 7, "初始力量+7"},
    [38] = {"鹰哥弓", 7, "初始敏捷+7"},
    [39] = {"神秘权杖", 7, "初始智力+7"},
    [40] = {"圣者遗物", 7, "攻速+10%"},
    [41] = {"空灵挂件", 7, "物理暴击+4%"},
    [42] = {"怨灵系带", 7, "法术暴击+4%"},

    [43] = {"力量护腕", 8, "初始力量+8"},
    [44] = {"猎鹰战刃", 8, "初始敏捷+8"},
    [45] = {"灵魂之戒", 8, "初始智力+8"},
    [46] = {"支配头盔", 8, "召唤物攻击暴击率+2%"},
    [47] = {"统帅头盔", 8, "召唤物攻击+2%"},
    [48] = {"疯狂面具", 8, "召唤物攻速+2%"},
    
    [49] = {"巫师之刃", 9, "初始力量+9"},
    [50] = {"飓风长戟", 9, "初始敏捷+9"},
    [51] = {"神圣法杖", 9, "初始智力+9"},
    [52] = {"韧鼓", 9, "物理伤害+2%"},
    [53] = {"腐蚀之球", 9, "神圣伤害+2%"},
    [54] = {"圣洁吊坠", 9, "法术伤害+2%"},
}

JingRui.PlayerJRItemPro = {}

function JingRui.Init()
    for id, itemData in pairs(JingRui.JRItems) do
        SaveStr(Jglobals.HSTB, Jglobals.JRItem_Name, id, itemData[1])
        SaveInteger(Jglobals.HSTB, Jglobals.JRItem_Dif, id, itemData[2])
        SaveStr(Jglobals.HSTB, Jglobals.JRItem_Desc, id, itemData[3])
        SaveStr(Jglobals.HSTB, Jglobals.JRItem_Art, id, "Icon\\JRItemIcon\\JRI" .. id .. ".blp")

    end
    local arr
    local index
    local JRItem_UnLock
    for _, playerID in pairs(Player_Index_Arr) do
        index = 1
        if 0 == playerID then
            JRItem_UnLock = Jglobals.JRItem_UnLock_0
        elseif 1 == playerID then
            JRItem_UnLock = Jglobals.JRItem_UnLock_1
        elseif 2 == playerID then
            JRItem_UnLock = Jglobals.JRItem_UnLock_2
        elseif 3 == playerID then
            JRItem_UnLock = Jglobals.JRItem_UnLock_3
        end
        for lv = 1, 9 do
            arr = DZAIP_GetJRItem_Data(playerID, lv)
            for i = 1, 6 do
                SaveInteger(Jglobals.HSTB, JRItem_UnLock, index, arr[i])
                index = index + 1
            end
        end
    end
    
	SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 330 )
end

function JingRui.GameEnd(playerID)
    local itemArr, pro = DZAIP_GetJRItem_Data(playerID, JingRui_LEVEL)
    local tempArr = {}
    
    for index, isUnlock in pairs(itemArr) do
        if 0 == isUnlock then
            AddArrAny(tempArr, index)
        end
    end
    if 0 < GetArrRealLen(tempArr) then
        if pro > GetRandomInt(1, 100) then
            local lockIndex = tempArr[GetRandomInt(1, GetArrRealLen(tempArr))]
            local itemID = (JingRui_LEVEL - 1) * 6 + lockIndex
            DisplayTextToAll("|cffffcc00恭喜"..GetPlayerNameStr(Player(playerID)).."|cffffcc00获得了" .. JingRui.JRItems[itemID][1] .. "（下局生效）", 10)
            DZAIP_SetJRItem_Unlock(playerID, JingRui_LEVEL, lockIndex)
        else
            DZAIP_SetJRItem_Pro(playerID, JingRui_LEVEL, pro + 5)
        end
    end
end

function JingRui.InitPlayerInfo(playerID)
    -- if true then return end
    if 8 ~= GAME_LEVEL then return end
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1171)

    local arr, pro
    local index = 1
	local attiredData = AttiredData.GetAttiredDataByID(playerID)

    JingRui.PlayerJRItemPro[playerID] = {}
    for lv = 1, 9 do
        arr, pro = DZAIP_GetJRItem_Data(playerID, lv)
        JingRui.PlayerJRItemPro[playerID][lv] = pro

        for _, isUnlock in pairs(arr) do
            if 0 ~= isUnlock then
                if 1 == index then
                    attiredData.attr[1] = attiredData.attr[1] + 1
                elseif 2 == index then
                    attiredData.attr[2] = attiredData.attr[2] + 1
                elseif 3 == index then
                    attiredData.attr[3] = attiredData.attr[3] + 1
                elseif 4 == index then
                    attiredData.dmg_phy_pro = attiredData.dmg_phy_pro + 0.01
                elseif 5 == index then
                    attiredData.dmg_rea_pro = attiredData.dmg_rea_pro + 0.01
                elseif 6 == index then
                    attiredData.dmg_mag_pro = attiredData.dmg_mag_pro + 0.01

                elseif 7 == index then
                    attiredData.attr[1] = attiredData.attr[1] + 2
                elseif 8 == index then
                    attiredData.attr[2] = attiredData.attr[2] + 2
                elseif 9 == index then
                    attiredData.attr[3] = attiredData.attr[3] + 2
                elseif 10 == index then
                    attiredData.attr[1] = attiredData.attr[1] + 2
                    attiredData.attr[2] = attiredData.attr[2] + 2
                    attiredData.attr[3] = attiredData.attr[3] + 2
                elseif 11 == index then
                    attiredData.atk_crit_dmg = attiredData.atk_crit_dmg + 0.05
                elseif 12 == index then
                    attiredData.mag_crit_dmg = attiredData.mag_crit_dmg + 0.05

                elseif 13 == index then
                    attiredData.attr[1] = attiredData.attr[1] + 3
                elseif 14 == index then
                    attiredData.attr[2] = attiredData.attr[2] + 3
                elseif 15 == index then
                    attiredData.attr[3] = attiredData.attr[3] + 3
                elseif 16 == index then
                    attiredData.atk_speed = attiredData.atk_speed + 0.05
                elseif 17 == index then
                    attiredData.atk_crit = attiredData.atk_crit + 0.02
                elseif 18 == index then
                    attiredData.mag_crit = attiredData.mag_crit + 0.02

                elseif 19 == index then
                    attiredData.attr[1] = attiredData.attr[1] + 4
                elseif 20 == index then
                    attiredData.attr[2] = attiredData.attr[2] + 4
                elseif 21 == index then
                    attiredData.attr[3] = attiredData.attr[3] + 4
                elseif 22 == index then
                    attiredData.dmg_phy_pro = attiredData.dmg_phy_pro + 0.02
                elseif 23 == index then
                    attiredData.dmg_rea_pro = attiredData.dmg_rea_pro + 0.02
                elseif 24 == index then
                    attiredData.dmg_mag_pro = attiredData.dmg_mag_pro + 0.02

                elseif 25 == index then
                    attiredData.attr[1] = attiredData.attr[1] + 5
                elseif 26 == index then
                    attiredData.attr[2] = attiredData.attr[2] + 5
                elseif 27 == index then
                    attiredData.attr[3] = attiredData.attr[3] + 5
                elseif 28 == index then
                    attiredData.atk = attiredData.atk + 20
                elseif 29 == index then
                    attiredData.pene_phy = attiredData.pene_phy + 0.02
                elseif 30 == index then
                    attiredData.pene_mag = attiredData.pene_mag + 0.02

                elseif 31 == index then
                    attiredData.attr[1] = attiredData.attr[1] + 6
                elseif 32 == index then
                    attiredData.attr[2] = attiredData.attr[2] + 6
                elseif 33 == index then
                    attiredData.attr[3] = attiredData.attr[3] + 6
                elseif 34 == index then
                    attiredData.attr[1] = attiredData.attr[1] + 6
                    attiredData.attr[2] = attiredData.attr[2] + 6
                    attiredData.attr[3] = attiredData.attr[3] + 6
                elseif 35 == index then
                    attiredData.atk_crit_dmg = attiredData.atk_crit_dmg + 0.05
                elseif 36 == index then
                    attiredData.mag_crit_dmg = attiredData.mag_crit_dmg + 0.05

                elseif 37 == index then
                    attiredData.attr[1] = attiredData.attr[1] + 7
                elseif 38 == index then
                    attiredData.attr[2] = attiredData.attr[2] + 7
                elseif 39 == index then
                    attiredData.attr[3] = attiredData.attr[3] + 7
                elseif 40 == index then
                    attiredData.atk_speed = attiredData.atk_speed + 0.1
                elseif 41 == index then
                    attiredData.atk_crit = attiredData.atk_crit + 0.04
                elseif 42 == index then
                    attiredData.mag_crit = attiredData.mag_crit + 0.04

                elseif 43 == index then
                    attiredData.attr[1] = attiredData.attr[1] + 8
                elseif 44 == index then
                    attiredData.attr[2] = attiredData.attr[2] + 8
                elseif 45 == index then
                    attiredData.attr[3] = attiredData.attr[3] + 8
                elseif 46 == index then
                    attiredData.summoned.atk_crit = attiredData.summoned.atk_crit + 0.02
                elseif 47 == index then
                    attiredData.summoned.atk_pro = attiredData.summoned.atk_pro + 0.02
                elseif 48 == index then
                    attiredData.summoned.atk_speed = attiredData.summoned.atk_speed + 0.02

                elseif 49 == index then
                    attiredData.attr[1] = attiredData.attr[1] + 9
                elseif 50 == index then
                    attiredData.attr[2] = attiredData.attr[2] + 9
                elseif 51 == index then
                    attiredData.attr[3] = attiredData.attr[3] + 9
                elseif 52 == index then
                    attiredData.dmg_phy_pro = attiredData.dmg_phy_pro + 0.02
                elseif 53 == index then
                    attiredData.dmg_rea_pro = attiredData.dmg_rea_pro + 0.02
                elseif 54 == index then
                    attiredData.dmg_mag_pro = attiredData.dmg_mag_pro + 0.02
                end
            end
            index = index + 1
        end
    end
end