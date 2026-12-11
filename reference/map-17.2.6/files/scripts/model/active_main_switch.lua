--[[目前活动：1------神符活动；
             2------新年活动之烟花；
             3------新年活动之灯笼；
             4------新年活动之锣鼓；
             5------新年活动之装备；
             9------活动彩蛋。]]--
local japi = require "jass.japi"
ActOpenActivity = 0
--开关撒礼物
-- Christmas_give_gift = false
--MonsterShow文件
function Active_Main_Wave()
    if(1 == cur_monLv) then
        ActOpenActivity = Jglobals.ActOpenActivity
    end
    --13为保留代码，以下无效
    if 13 == ActOpenActivity then
        return
    end
    if 1 <= ActOpenActivity then
        --新年活动 开启神符
        RuneRefresh()
        --开启活动介绍
        ShowCaishen()
    end

    --聚灵塔
    if 0 <= ActOpenActivity then
        if(1 == cur_monLv) then
            ShowPagoda()
        end
    end

    --锻造台
    if 2 <= ActOpenActivity then
        if(1 == cur_monLv) then
            --展示锻造台
            ShowForging()
        end
        if 25 <= cur_monLv and 0 == ModuloReal(cur_monLv, 5) then
            FPurchase_second()
            DisplayTextToAll("锻造台|cffffcc00可锻造次数+1|r，需要购买高级装备的玩家可以前去选购！", 5)
            if(25 == cur_monLv ) then
                RemoveForgingShop()
            end
        end
    end

    if 4 <= ActOpenActivity then
        --活动 创建冰棍 或 新年灯笼
        if(1 == cur_monLv) then
            New_Year_Lantern()
        end
    end

    if 5 <= ActOpenActivity then
        --新年活动 创建烟花
        New_Year_Fireworks()
    end 


    if 6 <= ActOpenActivity then
        --夏日活动 创建西瓜或锣鼓或南瓜
        if(15 == cur_monLv) then
            New_Year_Moster()
        end
    end
 
--[[     if 9 <= ActOpenActivity then
        --触发新年彩蛋
        if(2 > GetRandomInt(1, 100)) then
            Activity_Open()
        end
    end ]]
end
--Skill文件
function Active_Main_Damage(unit,defUnit,damage)
--[[     if 9 <= ActOpenActivity then
        --触发新年彩蛋   这里应该排除金币怪吧
        if(UnitIsHero(defUnit) and GetUnitState(defUnit, UNIT_STATE_LIFE) == GetUnitState(defUnit, UNIT_STATE_MAX_LIFE) and 
            GetUnitState(defUnit, UNIT_STATE_MAX_LIFE) < damage and GetUnitTypeId(defUnit) ~= GetId('m999') and GetUnitTypeId(defUnit) ~= GetId('m998') and 30 > GetRandomInt(1, 100)) then
            Activity_Open()
        end
        --新年彩蛋麋鹿车
        if(-1 ~= IsInTable(defUnit, Activity_mon_Arr)) then
            Activity_Damage_Event(attacker, defUnit)
        end
    end ]]
    --灭世剑
    if(nil ~= HasItem(unit, GetId('i342')) and UnitIsHero(defUnit))then
        damage = damage * 1.2
    end
    --智灭
    if(nil ~= HasItem(unit, GetId('i345')) and 0 ~= japi.EXGetEventDamageData(2))then
        SetMagicDamage(unit, defUnit, GetHeroInt(unit, true)*3)
    end
    --
    --法术伤害相关加减
    if(isMagicDamage(japi.EXGetEventDamageData(4))) then
        --法术棱镜
        if(nil ~= HasItem(unit, GetId('i344')))then
            damage = damage * 1.28
        end

    end
   -- japi.EXSetEventDamage(damage)

    return damage
    --[[     --物理伤害相关加减
    if(isPhyDamage(japi.EXGetEventDamageData(4))) then

    end ]]

  --[[   --神圣伤害相关加减
    if(isRealDamage(japi.EXGetEventDamageData(4))) then

    end ]]
end

function Active_Main_Dead(realAtker,deathUnit)
    if 4 <= ActOpenActivity then
        --新年活动 创建灯笼（不算上幻象和马甲）或者雪糕
        if(false == IsUnitIllusion(deathUnit) and false == IsTemp(deathUnit) and 2 > GetRandomInt(1,300) and 0 == Game_Mode)then
            CreateItem(GetId("y012"), GetUnitX(deathUnit), GetUnitY(deathUnit))
        end
    end

    if 6 <= ActOpenActivity then
        --锣鼓、西瓜、南瓜
        if(GetUnitTypeId(deathUnit) ==  GetId('m581') or GetUnitTypeId(deathUnit) == GetId('m582') or GetUnitTypeId(deathUnit) == GetId('m583'))then
            m581_Monster(realAtker,deathUnit)
        end
    end

    if(UnitIsHero(deathUnit) and nil ~= HasItem(realAtker, GetId('i340')))then
        --海盗帽
        local random = GetRandomInt(1,10)
        if random > 8 then
            CreateItemLoc(GetId("i718"), GetUnitLoc(deathUnit))
        end
    end
end

function Active_Main_Ability()
--[[     if 9 <= ActOpenActivity then
        --触发新年彩蛋
        if(4 > GetRandomInt(1, 100)) then
            Activity_Open()
        end
        --触发新年彩蛋
        if(4 > GetRandomInt(1, 100)) then
            Activity_Open()
        end
    end ]]
end

function Active_Main_Level()
--[[     if 9 <= ActOpenActivity then
        --触发新年彩蛋
        if(30 == level and 2 > GetRandomInt(1, 100)) then
            Activity_Open()
        end
    end ]]
end

local FShop_Arr = {
    [GetId('i362')] = 300,
    [GetId('i363')] = 300,
    [GetId('i364')] = 600,
    [GetId('i365')] = 600,
    [GetId('i366')] = 1000,
    [GetId('i367')] = 1500,
    [GetId('i368')] = 2000,
    [GetId('i753')] = 1500,
    [GetId('i754')] = 1500,
    [GetId('i755')] = 1500,
    [GetId('i756')] = 1500,
    [GetId('i757')] = 1300,
    [GetId('i758')] = 1500,
}
--聚灵塔
function Item_Jshop_Buy()
    local unit = GetBuyingUnit()
    local itemID = GetItemTypeId(GetSoldItem())
    local playerID = GetPlayerId(GetOwningPlayer(unit))
    local index = IsInTable(playerID, Player_Index_Arr)
    --杀敌数
    local Number = Multiboard_Players_kills[index]
    --对应物品所消耗的杀敌数
    local ItemType = FShop_Arr[itemID]
    if nil ~= ItemType  then
        if Number >= ItemType then
            Number = Number - ItemType
            Multiboard_Players_kills[index] = Number
            if itemID == GetId('i362') then   
                AdjustPlayerStateBJ( 2000, GetOwningPlayer(unit), PLAYER_STATE_RESOURCE_GOLD )
                print_player(playerID,"兑换成功,获得|cffffcc002000金币|r")
            elseif itemID == GetId('i363')  then 
                UnitAddItem( unit, CreateItem(GetId('i401'), GetUnitX(unit), GetUnitY(unit)) )
                UnitAddItem( unit, CreateItem(GetId('i411'), GetUnitX(unit), GetUnitY(unit)) )
                print_player(playerID,"兑换成功,获得|cffffcc001级宝箱+钥匙|r")
            elseif itemID == GetId('i364')  then 
                AdjustPlayerStateBJ( 5000, GetOwningPlayer(unit), PLAYER_STATE_RESOURCE_GOLD )
                print_player(playerID,"兑换成功,获得|cffffcc005000金币|r")
            elseif itemID == GetId('i365')  then 
                UnitAddItem( unit, CreateItem(GetId('i402'), GetUnitX(unit), GetUnitY(unit)) )
                UnitAddItem( unit, CreateItem(GetId('i412'), GetUnitX(unit), GetUnitY(unit)) )
                print_player(playerID,"兑换成功，获得|cffffcc002级宝箱+钥匙|r")
            elseif itemID == GetId('i366')  then 
                UnitAddItem( unit, CreateItem(GetId('i403'), GetUnitX(unit), GetUnitY(unit)) )
                UnitAddItem( unit, CreateItem(GetId('i413'), GetUnitX(unit), GetUnitY(unit)) )
                print_player(playerID,"兑换成功,获得|cffffcc003级宝箱+钥匙|r")
            elseif itemID == GetId('i367')  then 
                UnitAddItem( unit, CreateItem(GetId('i404'), GetUnitX(unit), GetUnitY(unit)) )
                UnitAddItem( unit, CreateItem(GetId('i414'), GetUnitX(unit), GetUnitY(unit)) )
                print_player(playerID,"兑换成功,获得|cffffcc004级宝箱+钥匙|r")
            elseif itemID == GetId('i368')  then 
                local RandomNumber = GetRandomInt(1, 3)
                if 1 == RandomNumber then
                    UnitAddItem( unit, CreateItem(GetId('i132'), GetUnitX(unit), GetUnitY(unit)) )
                    print_player(playerID,"兑换成功,获得|cffffcc00完美的妖刀村正|r")
                 elseif 2 == RandomNumber then
                    UnitAddItem( unit, CreateItem(GetId('i134'), GetUnitX(unit), GetUnitY(unit)) )
                    print_player(playerID,"兑换成功,获得|cffffcc00完美的妖刀竹光|r")
                 elseif 3 == RandomNumber then
                    UnitAddItem( unit, CreateItem(GetId('i263'), GetUnitX(unit), GetUnitY(unit)) )
                    print_player(playerID,"兑换成功,获得|cffffcc00完美的妖刀鬼切|r")
                end
            elseif itemID == GetId('i753')  then 
                UnitAddItem( unit, CreateItem(GetId('i442'), GetUnitX(unit), GetUnitY(unit)) )
                print_player(playerID,"兑换成功，获得|cffffcc00永恒闪电|r")
            elseif itemID == GetId('i754')  then 
                UnitAddItem( unit, CreateItem(GetId('i443'), GetUnitX(unit), GetUnitY(unit)) )
                print_player(playerID,"兑换成功，获得|cffffcc00力量宝石|r")
            elseif itemID == GetId('i755')  then 
                UnitAddItem( unit, CreateItem(GetId('i444'), GetUnitX(unit), GetUnitY(unit)) )
                print_player(playerID,"兑换成功，获得|cffffcc00敏捷宝石|r")
            elseif itemID == GetId('i756')  then 
                UnitAddItem( unit, CreateItem(GetId('i445'), GetUnitX(unit), GetUnitY(unit)) )
                print_player(playerID,"兑换成功，获得|cffffcc00智慧宝石|r")
            elseif itemID == GetId('i757')  then 
                UnitAddItem( unit, CreateItem(GetId('i449'), GetUnitX(unit), GetUnitY(unit)) )
                print_player(playerID,"兑换成功，获得|cffffcc00湮灭之眼|r")
            elseif itemID == GetId('i758')  then 
                UnitAddItem( unit, CreateItem(GetId('i451'), GetUnitX(unit), GetUnitY(unit)) )
                print_player(playerID,"兑换成功，获得|cffffcc00净魂之魄|r")
            end
            LeaderboardSetItemValue(Multiboard_panel, LeaderboardGetPlayerIndex(Multiboard_panel, Player(playerID)), Number)
        else
            print_player(playerID,"当前杀敌数不足，无法兑换该物品")
        end
        
    end

end


--锻造台使用次数
local FPurchase_Frequency = {}
local FPurchase_Money = {}
function FPurchase_second()
    for i,v in pairs(Player_Index_Arr) do
        if FPurchase_Frequency[v] == nil then
            FPurchase_Frequency[v] = 0
        end
        FPurchase_Frequency[v] = FPurchase_Frequency[v] + 1
    end
end
--锻造台
function Item_FPshop_Buy()
    local unit = GetBuyingUnit()
    local itemID = GetItemTypeId(GetSoldItem())
    local playerID = GetPlayerId(GetOwningPlayer(unit))
    local index = IsInTable(playerID, Player_Index_Arr)
    if FPurchase_Money[index] == nil then
        FPurchase_Money[index] = 0
    end
    --金币增加次数
    local FShopMoney = FPurchase_Money[index]
    --需要消耗金币数量
    local FShopNumber = 30000 + FShopMoney * 5000
    --锻造次数
    local FShopData = FPurchase_Frequency[playerID]
    if (0 < FShopData) and ( GetPlayerState(GetOwningPlayer(unit), PLAYER_STATE_RESOURCE_GOLD) >= FShopNumber ) then
        FShopData = FShopData - 1
        FShopMoney = FShopMoney + 1
        FPurchase_Money[index] = FShopMoney
        FPurchase_Frequency[playerID] = FShopData
       -- AdjustPlayerStateBJ( -FShopNumber, GetOwningPlayer(unit), PLAYER_STATE_RESOURCE_GOLD )

        SetPlayerState(Player(playerID), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(playerID), PLAYER_STATE_RESOURCE_GOLD) - FShopNumber)
        if itemID == GetId('i369') then
            UnitAddItem( unit, CreateItem(GetId('i305'), GetUnitX(unit), GetUnitY(unit)) )
            print_player(playerID,"锻造成功,获得|cffffcc00圣剑制作书|r")
        elseif itemID == GetId('i370') then
            UnitAddItem( unit, CreateItem(GetId('i311'), GetUnitX(unit), GetUnitY(unit)) )
            print_player(playerID,"锻造成功,获得|cffffcc00阿哈利姆神杖制作书|r")
        elseif itemID == GetId('i371') then
            UnitAddItem( unit, CreateItem(GetId('i321'), GetUnitX(unit), GetUnitY(unit)) )
            print_player(playerID,"锻造成功,获得|cffffcc00灰烬兜帽制作书|r")
        elseif itemID == GetId('i372') then
            UnitAddItem( unit, CreateItem(GetId('i303'), GetUnitX(unit), GetUnitY(unit)) )
            print_player(playerID,"锻造成功,获得|cffffcc00索利达尔-群星之怒制作书|r")
        elseif itemID == GetId('i373') then
            UnitAddItem( unit, CreateItem(GetId('i317'), GetUnitX(unit), GetUnitY(unit)) )
            print_player(playerID,"锻造成功,获得|cffffcc00斩敌巨斧制作书|r")
        elseif itemID == GetId('i374') then
            UnitAddItem( unit, CreateItem(GetId('i323'), GetUnitX(unit), GetUnitY(unit)) )
            print_player(playerID,"锻造成功,获得|cffffcc00遗物之刃制作书|r")
        elseif itemID == GetId('i375') then
            UnitAddItem( unit, CreateItem(GetId('i324'), GetUnitX(unit), GetUnitY(unit)) )
            print_player(playerID,"锻造成功,获得|cffffcc00雪落法杖制作书|r")
        elseif itemID == GetId('i376') then
            UnitAddItem( unit, CreateItem(GetId('i315'), GetUnitX(unit), GetUnitY(unit)) )
            print_player(playerID,"锻造成功,获得|cffffcc00知识之书制作书|r")
        elseif itemID == GetId('i377') then
            UnitAddItem( unit, CreateItem(GetId('i331'), GetUnitX(unit), GetUnitY(unit)) )
            print_player(playerID,"锻造成功,获得|cffffcc00魔焰之心制作书|r")
        elseif itemID == GetId('i378') then
            UnitAddItem( unit, CreateItem(GetId('i333'), GetUnitX(unit), GetUnitY(unit)) )
            print_player(playerID,"锻造成功,获得|cffffcc00永恒之物制作书|r")
        end
    else
        print_player(playerID,"当前锻造台|cffffcc00购买次数不足或金币不足|r，无法购买该物品")
    end


end