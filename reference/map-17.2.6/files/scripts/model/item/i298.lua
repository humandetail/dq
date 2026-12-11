
local Shop_FinishItem_Arr = {
    {GetId('i264'),"|cffffcc00神力庇护：|r|n-使形态变化后的【等级压制】星级提升|cff66CD00（必定成功）|r。|n|n|cff838B8B据说它属于一位遥远的东方圣人。|r"},
    {GetId('i265'),"|cffffcc00属性：|r|n-增加2000点魔法值。|n-增加100点智力。|n|cffffcc00魔法虚弱：|r|n-使自身的法术伤害无视35%的魔法抗性。|n|n|cff838B8B一位古代邪神的武器，可以腐蚀敌人的精神。"},
    {GetId('i267'),"|cffffcc00属性：|r|n-增加300点攻击力。|n-增加100点敏捷。|n|cffffcc00穿刺技巧：|r|n-自身的攻击无视敌人35%护甲。|n|n|cff838B8B一位有名的工匠使用已经绝迹的龙晶打造而成。"},
    {GetId('i269'),"|cffffcc00属性：|r|n-增加50点全属性。|n|cffffcc00侵蚀雾霭（光环）：|r|n-减少周围900范围敌人90点护甲（不可以和鱼人守卫的技能“侵蚀雾霭”叠加）。|n|n|cff838B8B鱼人守卫的鳞甲？或者是它祖先留下的。"},
    {GetId('i270'),"|cffffcc00属性：|r|n-增加40点全属性。|n|cffffcc00驯服（光环）：|r|n-能够大幅度提升周围900范围内召唤物的攻击速度、移动速度、攻击力以及20%的伤害增幅。|n|n|cff838B8B战争之神提尔手中的旗帜，能够极大的鼓舞士气。"},
    {GetId('i276'),"|cffffcc00属性：|r|n-增加100点攻击力。|n|cffffcc00灼烧：|r|n-对周围900范围内的敌人每秒造成1000点法术伤害（唯一被动，多个灼烧不叠加）|n|cffffcc00上古封印：|r|n-封印目标当前生命值的40%(深渊BOSS为10%)，6秒后封印解除，解除后返还被封印生命值的80%(目标被封印期间，再次受到封印将无效）。|n|n|cff838B8B传闻这个道具能锁住时间。"},
    {GetId('i281'),"|cffffcc00属性：|r|n-增加60点力量。|n-增加20点敏捷。|n-增加20点智力。|n|cffffcc00冥火暴击：|r|n-使目标眩晕5秒，在此期间所受到的伤害增加10%（只能对BOSS释放，同一个单位8秒内只会受到一次效果）。|n|n|cff838B8B来自骷髅王的诅咒。|r"},
    {GetId('i301'),"|cffffcc00属性：|r|n-增加800点主属性（只有鱼人族使用才会有效果，即：鱼人守卫、鱼人夜行者、美杜莎、潮汐猎人）。|n|n|cff838B8B这支戟只会侍奉自己认可之人。"},
    {GetId('i334'),"|cffffcc00属性：|r|n-增加80点力量。|n-增加80点敏捷。|n-增加80点智力。|n-增加50%攻速。|n|cffffcc00鏖战（唯一被动）：|r|n-增加自身所有伤害15%。|n|n|cff838B8B三元重戟天下无敌！|r"},
    {GetId('i337'),"|cffffcc00属性：|r|n-增加80点力量。|n-增加80点敏捷。|n-增加80点智力。|n|cffffcc00提尔之神力：|r|n-自身召唤物增加150%攻击速度，攻击力受到的全属性加成系数+40%(无尽中+100%)。|n|cffffcc00契约之力：|r|n-同时拥有契约-红、契约-绿、契约-蓝三者之力。|n|n|cff838B8B战争与正义之神护佑着你！|r"},
}

--初始化
function i298_Init()
    for i, v in pairs(Shop_FinishItem_Arr) do
        SaveInteger(Jglobals.HSTB, Jglobals.TZItem_ITEMID, i, v[1])
        SaveStr(Jglobals.HSTB, Jglobals.TZItem_ITEMDesc, i, v[2])
    end
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 1174 )
    
    local trig = CreateTrigger()
	TriggerRegisterPlayerStateEvent(trig, Player(11), PLAYER_STATE_RESOURCE_GOLD, EQUAL, 1172)
    TriggerAddAction(trig, i298_SelectChallengeItem)
    trig = CreateTrigger()
	TriggerRegisterPlayerStateEvent(trig, Player(11), PLAYER_STATE_RESOURCE_GOLD, EQUAL, 1173)
    TriggerAddAction(trig, i298_CloseChallengeItemPanel)
end

--打开面板
function i298_OpenChallengeItemPanel(unit)
    local player = GetOwningPlayer(unit)
    local playerID = GetPlayerId(player)
    
    if 21 > cur_monLv then
        DisplayTimedTextToPlayer(player, 0, 0, 8, "|cffffcc00请在21波之后打开|r")
        local worker = Player_Build_Box[playerID + 1]
        local itemNew = CreateItem(GetId("i298"), GetUnitX(worker), GetUnitY(worker))
        UnitAddItem( worker, itemNew)
        AddArrAny(ItemLock_ALL[playerID + 1], itemNew)
        return
    end

    local key = 331
    if 0 == playerID then
        key = 331
    elseif 1 == playerID then
        key = 332
    elseif 2 == playerID then
        key = 333
    elseif 3 == playerID then
        key = 334
    end
    SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, key)
end

--关闭面板
function i298_CloseChallengeItemPanel()
    local playerID = Jglobals.TZItem_Select_PlayerID
    local worker = Player_Build_Box[playerID + 1]
    local itemNew = CreateItem(GetId("i298"), GetUnitX(worker), GetUnitY(worker))
    UnitAddItem( worker, itemNew)
    AddArrAny(ItemLock_ALL[playerID + 1], itemNew)
end

local i298_Flag = {0,0,0,0}
--给与道具
function i298_SelectChallengeItem()
    local playerID = Jglobals.TZItem_Select_PlayerID
    local itemID = Jglobals.TZItem_Select_ItemID
    local worker = Player_Build_Box[playerID + 1]
    if i298_Flag[playerID + 1] ~= 0 then
        return
    end
    UnitAddItem( worker, CreateItem(itemID, GetUnitX(worker), GetUnitY(worker)))
    i298_Flag[playerID + 1] = 1
end