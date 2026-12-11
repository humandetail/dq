

local F9_Message = {
    {
        "指令", 
        "|c000EEE00-bz：查看<刀圈春季本>成就。|r|n|cffCD2626-xj：查看<刀圈夏季本>成就。|r|n|cffffcc00-qj：查看<刀圈秋季本>成就。|r|n|cffFFFFFF-dj：查看<刀圈冬季本>成就。|r|n|c000EEE00-cj：查看<刀圈春季战令>成就。|n-XZ：查看<刀圈夏季战令>成就。|n-jf：查看积分等信息。|n-wj：查看无尽记录。|n-sy：查看深渊记录。|n-Help：开关队友帮助。|n-GQL XXX：打钱给其他玩家，'L'为数字，代表几楼玩家，'XXX'为多少金币。|n-TX：开启/关闭大部分特效(主机输入有效)。|n-LXs：雪落法杖吟唱设置为几秒，'s'为数字，代表几秒。|n-Gold：查询某些英雄技能额外获得的金钱。|n-Kaerxxxx(0~9):设置选中的卡尔的序列施法顺序。|r|n-OFFKaer:取消该卡尔的序列施法。|n-SKIN：查询自己从回归福袋里能够得到的皮肤。|n-SKINALL：查询自己的皮肤(还没开发完，所以此功能暂无，先挖个坑)。|n-closeH：关闭本局游戏内自己的助手功能。|n-tz++：增加每次点击的一点透支点。|n-tz--：减少每次点击的一点透支点。|n++：视角调高。|n--：视角调低。"
    },
    {
        "积分与信誉算法", 
        "|cff5CACEE积分算法|r：积分可以在中间积分商店处兑换皮肤或者道具。积分算法：每击杀100个怪增加1点积分。注意：秒退情况不会保存当局积分！正常玩一局游戏都会增加积分（包括失败、通关最终BOSS、进入无尽或深渊），通关最终BOSS后再退出没有进入无尽或者深渊也会有积分。|n|cff5CACEE信誉算法|r：信誉分代表玩家在团队模式中的早退表现，在团队模式中22波之后提前退出的玩家会-10点信誉分（最低0点），进行一局团队模式游戏并且在22波之后正常结束+5点信誉分（最高100点）。个人模式不受影响。"
    },
    {
        "关于每周SSR轮换", 
        "|cff5CACEE每周轮换SSR说明|r：所有SSR(包括商城英雄)都会在积分商店每周轮换，只需要花费100游戏积分与一张SR卡牌，即可兑换当前轮换的SSR英雄。SSR轮换顺序如下：炼金术士、祈求者、谜团、末日使者、骷髅弓箭手、幽鬼、灵魂守卫、宙斯、幻影刺客、孙悟空、秀逗魔导师、屠夫、牛头人酋长。"
    },
    {
        "关于英雄熟练度", 
        "|cff5CACEE英雄熟练度说明|r：地图等级5级以上的玩家击杀所有roshan会给场上的英雄发放|r|cffFFFF00英雄专属熟练度|r30点，且当玩家安全度过30波和击杀roshan会发放|r|cffFFFF00通用熟练度|r50点。可在图鉴中将通用熟练度分配给自己喜欢的英雄，提升熟练度等级。|cffEE7621(刀圈助手额外增加50%熟练度)|r|n|cffFFFF00英雄专属熟练度：|r专属于英雄的熟练度，熟练度越高英雄越强。|r|n|cffFFFF00通用熟练度：|r可以在图鉴内将通用熟练度自由分配成英雄专属熟练度，提升战斗力。|r"
    },
    {
        "祈求者卡尔技能指令详细介绍", 
        "|cff5CACEE-Kaer|r：选中要设置的卡尔，输入-Kaer+技能代号。在智能施法状态下，会进入序列施法状态。比如-kaer1234，卡尔会按顺序释放阳炎冲击、混沌陨石、熔炉精灵、急速冷却。|n|cff5CACEE-OFFKaer|r：选中要设置的卡尔，输入-OFFkaer，关闭序列施法状态。|n技能名称 元素比例 代号|n阳炎冲击  [|cffff0000EEE|r]   1|n混沌陨石  [|cffff0000EE|r|cff00ffffW|r]   2|n熔炉精灵  [|cffff0000EE|r|cff1E90FFQ|r]   3|n急速冷却  [|cff1E90FFQQQ|r]   4|n幽灵漫步  [|cff1E90FFQQ|r|cff00ffffW|r]   5|n寒冰之墙  [|cff1E90FFQQ|r|cffff0000E|r]   6|n灵动迅捷  [|cff00ffffWW|r|cffff0000E|r]   7|n强袭飓风  [|cff00ffffWW|r|cff1E90FFQ|r]   8|n电磁脉冲  [|cff00ffffWWW|r]   9|n超震声波  [|cff1E90FFQ|r|cff00ffffW|r|cffff0000E|r]   0",
    },
    {
        "末日使者/大魔导师（暂未登场）可偷取技能详情", 
        "第一次偷取获得技能并随机获得技能等级，之后每次偷取会升级该技能，最高4级。|n末日使者更换技能需要在关闭智能施法状态下。|n|Cff00ff00第5波|r：|cffEE7621光之守卫|r-|Cffffff00查克拉魔法|r|n|Cff00ff00第9波|r：|cffEE7621军团指挥官|r-|Cffffff00压倒性优势|r|n|Cff00ff00第10波|r：|cffEE7621斧王|r-|Cffffff00狂战士的怒吼|r|n|Cff00ff00第15波|r：|cffEE7621蛇发女妖|r-|Cffffff00秘术异蛇|r|n|Cff00ff00第17波|r：|cffEE7621鱼人守卫|r-|Cffffff00鱼人碎击|r|n|Cff00ff00第18波|r：|cffEE7621熊战士|r-|Cffffff00超强力量|r|n|Cff00ff00第20波|r：|cffEE7621半人马酋长|r-|Cffffff00马蹄践踏|r|n|Cff00ff00第24波|r：|cffEE7621龙骑士|r-|Cffffff00龙族血统|r|n|Cff00ff00第25波|r：|cffEE7621血魔|r-|Cffffff00嗜血渴望|r|n|Cff00ff00第26波|r：|cffEE7621巫妖|r-|Cffffff00邪恶祭祀|r/|Cffffff00冰霜魔盾|r（彩蛋技能）|n|Cff00ff00第27波|r：|cffEE7621死亡先知|r-|Cffffff00吸魂巫术|r|n|Cff00ff00第28波|r：|cffEE7621赏金猎人|r-|Cffffff00追踪术|r|n|Cff00ff00第30波|r：|cffEE7621幻影刺客|r-|Cffffff00恩赐解脱|r|n|Cff00ff00第31波|r：|cffEE7621末日使者|r-|Cffffff00阎刃|r|n|Cff00ff00第33波|r：|cffEE7621食人魔魔法师|r-|Cffffff00嗜血术|r|n|Cff00ff00第34波|r：|cffEE7621大魔导师|r-|Cffffff00失效立场|r|n|Cff00ff00第35波|r：|cffEE7621暗影牧师|r-|Cffffff00编织|r|n|Cff00ff00第37波|r：|cffEE7621混沌骑士|r-|Cffffff00混乱之箭|r|n|Cff00ff00第40波|r：|cffEE7621敌法师|r-|Cffffff00闪烁|r|n|Cff00ff00第45波|r：|cffEE7621撼地神牛|r-|Cffffff00强化图腾|r|n|Cff00ff00第48波|r：|cffEE7621狼人|r-|Cffffff00召狼|r|n|Cff00ff00第52波|r：|cffEE7621伐木机|r-|Cffffff00死亡旋风|r|n|Cff00ff00第53波|r：|cffEE7621潮汐猎人|r-|Cffffff00巨浪|r|n|Cff00ff00Boss|r：|cffEE7621肉山|r-|Cffffff00力量压制|r"
    },
    {
        "吃鸡模式规则", 
        "|cffffcc00活到最后，最先击杀roushan的即为赢家！！！|r|n1、|cffffcc00开局的英雄选择卡片相同。|r|n2、|cffffcc00游戏中会掉落不同的卡片，合理利用卡片效果来战胜对手。|r|n3、|cffffcc0020波之后你的英雄会随机出现在敌人的场上，每个占2个上限。|r|n4、|cffffcc00每个玩家被淘汰的时候都会重置所有人的卡片商店价格。|r|n5、|cffffcc00胜利者可以获得场上所有人的积分。|r|n6、|cffffcc0020波以后每5波都会自动透支1点。|r"
    }
}


function F9_Create()
    local message
    for i,v in pairs(F9_Message) do
        message = CreateQuest()
        QuestSetTitle(message, v[1])
        QuestSetDescription(message, v[2])
        QuestSetIconPath(message, "ReplaceableTextures\\CommandButtons\\BTNRallyPoint.blp")
        QuestSetCompleted(message, false)
    end
end