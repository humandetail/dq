ChallengeShop = {}
local japi = require "jass.japi"
local BOSS_shop = nil
local BOSS_shop_Flag = nil
local Text_BOSS_shop1 = nil
Player_BOSS_Shop = {}

local Shop_BOSS_ARR = {}
local BOSS_ID = {0, 0, 0, 0}
local BOSS_LV = {0, 0, 0, 0}
local BOSS_List = {
    {"树精卫士", "m50", 1, 0},
    {"刚背兽", "m51", 1, 0},
    {"魅惑魔女", "m52", 12, 0.5},
    {"神灵武士", "m53", 1, 0},
    {"鱼人守卫", "m54", 1, 0},
    {"兽王", "m55", 1, 0},
    {"不朽尸王", "m56", 1, 0},
    {"骷髅王", "m57", 1, 0},
    {"先知", "m59", 1, 0},
    {"美杜莎", "m60", 1, 0},
}
CDTime = 240
CDTimeCur_Players = {}
local challengFlag = {0,0,0,0}
local BossShop_Data = {
    [GetId("J511")] = {
        id = 2,
        Art = "ReplaceableTextures\\CommandButtons\\BTNRazorback.blp",
        Tip = "|cffffcc00刚背兽|r",
        Ubertip_1 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：10 x 1个|r|n|cffffcc00挑战难度：|r|cff66CD00★★|r|n|cffffcc00击杀奖励：|r|cff66CD003000金币|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[神能宝石]|r|n|cffffcc00怪物特性：|r|cffEE0000大大降低来自自己背后的伤害。|r|n|cff838B8B点击开始第一次挑战|r",
        Ubertip_2 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：25 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★★|r|n|cffffcc00击杀奖励：|r|cff5CACEE300木材|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[神能宝石]|r|n|cffffcc00怪物特性：|r|cffEE0000大大降低来自自己背后的伤害。|r|n|cff838B8B点击开始第二次挑战|r",
        Ubertip_3 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：40 x 1个|r|n|cffffcc00挑战难度：|r|cffEE7621★★★★|r|n|cffffcc00击杀奖励：|r|cffEE7621解锁道具|r|cffEE7621[神能宝石]|r|n|cffffcc00怪物特性：|r|cffEE0000大大降低来自自己背后的伤害。|r|n|cff838B8B点击开始第三次挑战|r",
    },
    [GetId("J512")] = {
        id = 3,
        Art = "ReplaceableTextures\\CommandButtons\\BTNDryad.blp",
        Tip = "|cffffcc00魅惑魔女|r",
        Ubertip_1 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：1 x 12个|r|n|cffffcc00挑战难度：|r|cff66CD00★|r|n|cffffcc00击杀奖励：|r|cff66CD003000金币|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[邪念法杖]|r|n|cffffcc00怪物特性：|r|cffEE0000减少攻击者大量攻速。|r|n|cff838B8B点击开始第一次挑战|r",
        Ubertip_2 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：2 x 12个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★★|r|n|cffffcc00击杀奖励：|r|cff5CACEE300木材|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[邪念法杖]|r|n|cffffcc00怪物特性：|r|cffEE0000减少攻击者大量攻速。|r|n|cff838B8B点击开始第二次挑战|r",
        Ubertip_3 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：3 x 12个|r|n|cffffcc00挑战难度：|r|cffEE7621★★★★|r|n|cffffcc00击杀奖励：|r|cffEE7621解锁道具|r|cff00F5FF[邪念法杖]|r|n|cffffcc00怪物特性：|r|cffEE0000减少攻击者大量攻速。|r|n|cff838B8B点击开始第三次挑战|r",
    },
    [GetId("J513")] = {
        id = 4,
        Art = "ReplaceableTextures\\CommandButtons\\BTNHeadHunterBerserker.blp",
        Tip = "|cffffcc00神灵武士|r",
        Ubertip_1 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：10 x 1个|r|n|cffffcc00挑战难度：|r|cff66CD00★|r|n|cffffcc00击杀奖励：|r|cff66CD003000金币|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[刺客之刃]|r|n|cffffcc00怪物特性：|r|cffEE0000血量越少，魔抗越高。|r|n|cff838B8B点击开始第一次挑战|r",
        Ubertip_2 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：20 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★★|r|n|cffffcc00击杀奖励：|r|cff5CACEE300木材|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[刺客之刃]|r|n|cffffcc00怪物特性：|r|cffEE0000血量越少，魔抗越高。|r|n|cff838B8B点击开始第二次挑战|r",
        Ubertip_3 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：35 x 1个|r|n|cffffcc00挑战难度：|r|cffEE7621★★★★|r|n|cffffcc00击杀奖励：|r|cffEE7621解锁道具|r|cff00F5FF[刺客之刃]|r|n|cffffcc00怪物特性：|r|cffEE0000血量越少，魔抗越高。|r|n|cff838B8B点击开始第三次挑战|r",
    },
    [GetId("J514")] = {
        id = 5,
        Art = "ReplaceableTextures\\CommandButtons\\BTNNagaMyrmidon.blp",
        Tip = "|cffffcc00鱼人守卫|r",
        Ubertip_1 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：10 x 1个|r|n|cffffcc00挑战难度：|r|cff66CD00★|r|n|cffffcc00击杀奖励：|r|cff66CD003000金币|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[鱼人鳞甲]|r|n|cffffcc00怪物特性：|r|cffEE0000移动速度较快，容易被减速。血量不足时会释放技能眩晕周围。|r|n|cff838B8B点击开始第一次挑战|r",
        Ubertip_2 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：20 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★|r|n|cffffcc00击杀奖励：|r|cff5CACEE300木材|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[鱼人鳞甲]|r|n|cffffcc00怪物特性：|r|cffEE0000移动速度较快，容易被减速。血量不足时会释放技能眩晕周围。|r|n|cff838B8B点击开始第二次挑战|r",
        Ubertip = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：30 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★★|r|n|cffffcc00击杀奖励：|r|cffEE7621解锁道具|r|cff00F5FF[鱼人鳞甲]|r|n|cffffcc00怪物特性：|r|cffEE0000移动速度较快，容易被减速。血量不足时会释放技能眩晕周围。|r|n|cff838B8B点击开始第三次挑战|r",
    },
    [GetId("J515")] = {
        id = 6,
        Art = "ReplaceableTextures\\CommandButtons\\BTNBeastMaster.blp",
        Tip = "|cffffcc00兽王|r",
        Ubertip_1 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：10 x 1个|r|n|cffffcc00挑战难度：|r|cff66CD00★|r|n|cffffcc00击杀奖励：|r|cff66CD003000金币|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[战争指挥官的旗帜]|r|n|cffffcc00怪物特性：|r|cffEE0000会召唤豪猪和战鹰，召唤物占5个空间。|r|n|cff838B8B点击开始第一次挑战|r",
        Ubertip_2 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：15 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★|r|n|cffffcc00击杀奖励：|r|cff5CACEE300木材|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[战争指挥官的旗帜]|r|n|cffffcc00怪物特性：|r|cffEE0000会召唤豪猪和战鹰，召唤物占5个空间。|r|n|cff838B8B点击开始第二次挑战|r",
        Ubertip_3 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：25 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★★|r|n|cffffcc00击杀奖励：|r|cffEE7621解锁道具|r|cff00F5FF[战争指挥官的旗帜]|r|n|cffffcc00怪物特性：|r|cffEE0000会召唤豪猪和战鹰，召唤物占5个空间。|r|n|cff838B8B点击开始第三次挑战|r",
    },
    [GetId("J516")] = {
        id = 7,
        Art = "ReplaceableTextures\\CommandButtons\\BTNZombie.blp",
        Tip = "|cffffcc00不朽尸王|r",
        Ubertip_1 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：10 x 1个|r|n|cffffcc00挑战难度：|r|cff66CD00★|r|n|cffffcc00击杀奖励：|r|cff66CD003000金币|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[琥珀净瓶]|r|n|cffffcc00怪物特性：|r|cffEE0000损失血量后会释放技能噬魂来回复生命值。|r|n|cff838B8B点击开始第一次挑战|r",
        Ubertip_2 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：20 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★|r|n|cffffcc00击杀奖励：|r|cff5CACEE300木材|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[琥珀净瓶]|r|n|cffffcc00怪物特性：|r|cffEE0000损失血量后会释放技能噬魂来回复生命值。|r|n|cff838B8B点击开始第二次挑战|r",
        Ubertip_3 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：30 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★★|r|n|cffffcc00击杀奖励：|r|cffEE7621解锁道具|r|cff00F5FF[琥珀净瓶]|r|n|cffffcc00怪物特性：|r|cffEE0000损失血量后会释放技能噬魂来回复生命值。|r|n|cff838B8B点击开始第三次挑战|r",
    },
    [GetId("J517")] = {
        id = 8,
        Art = "ReplaceableTextures\\CommandButtons\\BTNSkeletonArcher.blp",
        Tip = "|cffffcc00骷髅王|r",
        Ubertip_1 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：10 x 1个|r|n|cffffcc00挑战难度：|r|cff66CD00★|r|n|cffffcc00击杀奖励：|r|cff66CD003000金币|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[冥火诅咒]|r|n|cffffcc00怪物特性：|r|cffEE0000第一次死亡会重生。|r|n|cff838B8B点击开始第一次挑战|r",
        Ubertip_2 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：20 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★|r|n|cffffcc00击杀奖励：|r|cff5CACEE300木材|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[冥火诅咒]|r|n|cffffcc00怪物特性：|r|cffEE0000第一次死亡会重生。|r|n|cff838B8B点击开始第二次挑战|r",
        Ubertip_3 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：30 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★★|r|n|cffffcc00击杀奖励：|r|cffEE7621解锁道具|r|cff00F5FF[冥火诅咒]|r|n|cffffcc00怪物特性：|r|cffEE0000第一次死亡会重生。|r|n|cff838B8B点击开始第三次挑战|r",
    },
    [GetId("J518")] = {
        id = 9,
        Art = "ReplaceableTextures\\CommandButtons\\BTNFurion.blp",
        Tip = "|cffffcc00先知|r",
        Ubertip_1 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：10 x 1个|r|n|cffffcc00挑战难度：|r|cff66CD00★|r|n|cffffcc00击杀奖励：|r|cff66CD003000金币|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[提尔的祝福神像]|r|n|cffffcc00怪物特性：|r|cffEE0000先知运用自然之力获得大量生命值。|r|n|cff838B8B点击开始第一次挑战|r",
        Ubertip_2 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：20 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★|r|n|cffffcc00击杀奖励：|r|cff5CACEE300木材|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[提尔的祝福神像]|r|n|cffffcc00怪物特性：|r|cffEE0000先知运用自然之力获得大量生命值。|r|n|cff838B8B点击开始第二次挑战|r",
        Ubertip_3 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：30 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★★★|r|n|cffffcc00击杀奖励：|r|cffEE7621解锁道具|r|cff00F5FF[提尔的祝福神像]|r|n|cffffcc00怪物特性：|r|cffEE0000先知运用自然之力获得大量生命值。|r|n|cff838B8B点击开始第三次挑战|r",
    },
    [GetId("J519")] = {
        id = 10,
        Art = "ReplaceableTextures\\CommandButtons\\BTNNagaSeaWitch.blp",
        Tip = "|cffffcc00美杜莎|r",
        Ubertip_1 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：10 x 1个|r|n|cffffcc00挑战难度：|r|cff66CD00★|r|n|cffffcc00击杀奖励：|r|cff66CD003000金币|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[海神三叉戟]|r|n|cffffcc00怪物特性：|r|cffEE0000美杜莎的魔法盾可以抵达很高的伤害。|r|n|cff838B8B点击开始第一次挑战|r",
        Ubertip_2 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：20 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★|r|n|cffffcc00击杀奖励：|r|cff5CACEE300木材|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[海神三叉戟]|r|n|cffffcc00怪物特性：|r|cffEE0000美杜莎的魔法盾可以抵达很高的伤害。|r|n|cff838B8B点击开始第二次挑战|r",
        Ubertip_3 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：30 x 1个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★★★|r|n|cffffcc00击杀奖励：|r|cffEE7621解锁道具|r|cff00F5FF[海神三叉戟]|r|n|cffffcc00怪物特性：|r|cffEE0000美杜莎的魔法盾可以抵达很高的伤害。|r|n|cff838B8B点击开始第三次挑战|r",
    },
    [GetId("J520")] = {
        id = 1,
        Art = "ReplaceableTextures\\CommandButtons\\BTNTreant.blp",
        Tip = "|cffffcc00树精卫士|r",
        Ubertip_1 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：10个|r|n|cffffcc00挑战难度：|r|cff66CD00★|r|n|cffffcc00击杀奖励：|r|cff66CD003000金币|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[三元重戟]|r|n|cffffcc00怪物特性：|r|cffEE0000血量中等，移动速度较快。|r|n|cff838B8B点击开始第一次挑战|r",
        Ubertip_2 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：20个|r|n|cffffcc00挑战难度：|r|cff5CACEE★★|r|n|cffffcc00击杀奖励：|r|cff66CD00300木材|r|n|cffffcc00击杀三次：|r|cffEE7621解锁道具|r|cff00F5FF[三元重戟]|r|n|cffffcc00怪物特性：|r|cffEE0000血量中等，移动速度较快。|r|n|cff838B8B点击开始第二次挑战|r",
        Ubertip_3 = "|cffEE0000【重复挑战难度会提升，最多挑战3次】|r|n|n|cffffcc00怪物空间：30个|r|n|cffffcc00挑战难度：|r|cffEE7621★★★★|r|n|cffffcc00击杀奖励：|r|cffEE7621解锁道具|r|cff00F5FF[三元重戟]|r|n|cffffcc00怪物特性：|r|cffEE0000血量中等，移动速度较快。|r|n|cff838B8B点击开始第三次挑战|r",
    },
}

local function ShopBOSS_Create(locA, locB_index, arr)
    if(IsUnitHidden(BOSS_shop)) then
        return
    end
    local locB = GetRectCenter(pos_arr_monster_path[locB_index])
    local monster = CreateUnitAtLoc(Player(11), GetId(BOSS_List[BOSS_ID[locB_index + 1]][2] .. BOSS_LV[locB_index + 1]), locA, 0)
    local logo = ""
    if(0 == locB_index) then
        logo = "N701"
    elseif(1 == locB_index) then
        logo = "N702"
    elseif(2 == locB_index) then
        logo = "N703"
    else
        logo = "N704"
    end
    UnitAddAbility( monster, GetId(logo) )
    local lvFlg = GetGameLvFlag()
    SetUnitUserData(monster, tonumber("10050" .. locB_index))
    local addFlag = 1
    if(2 == GAME_ENDLESS_TYPE) then
        addFlag = 0.5 + 0.5 * GetArrRealLen(Player_Index_Arr)
    end
    SetUnitState( monster, UNIT_STATE_MAX_MANA, GetUnitState(monster, UNIT_STATE_MAX_MANA) * lvFlg * addFlag)
    SetUnitState( monster, UNIT_STATE_MANA,     GetUnitState(monster, UNIT_STATE_MAX_MANA) )
    SetUnitState( monster, UNIT_STATE_MAX_LIFE, GetUnitState(monster, UNIT_STATE_MAX_LIFE) * lvFlg * addFlag )
    SetUnitState( monster, UNIT_STATE_LIFE,     GetUnitState(monster, UNIT_STATE_MAX_LIFE))
	RemoveGuardPosition(monster)
    IssuePointOrderLoc(monster, "move", locB)
    CreateDamageTrig(monster, locB_index)
    AddArrAny(arr, monster)
    RemoveLocation(locB)
    UnitSetUsesAltIcon(monster, true)
    --极限模式加护甲魔抗
    if 6 == GAME_ENDLESS_TYPE then
        JX_AddDef(monster)
    end
    --精锐模式加护甲魔抗
    if 7 == GAME_ENDLESS_TYPE then
        JR_AddDef(monster)
    end
    monster = nil
end

local Shop_Boss_Delay_Timer = {}
local Shop_Boss_Delay_PlayerIndex = {}
local Shop_Boss_Delay_Count = {}
local Shop_Boss_Delay_MaxCount = {}
local Shop_Boss_Delay_MonArr = {}

local function ShopBOSS_show_timer_Handler()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, Shop_Boss_Delay_Timer)
    local playerId = Shop_Boss_Delay_PlayerIndex[index]
    local monArr = Shop_Boss_Delay_MonArr[index]
    Shop_Boss_Delay_Count[index] = Shop_Boss_Delay_Count[index] + 1
    ShopBOSS_Create(pos_arr_monster_start[playerId], playerId, monArr)
    if(Shop_Boss_Delay_Count[index] >= Shop_Boss_Delay_MaxCount[index]) then
        DestroyTimer(timer)
        Shop_Boss_Delay_PlayerIndex[index] = nil
        Shop_Boss_Delay_Count[index] = nil
        Shop_Boss_Delay_MaxCount[index] = nil
        Shop_Boss_Delay_MonArr[index] = nil
        Shop_Boss_Delay_Timer[index] = nil
    end
end

local function init_shop_BOSS(playerId)
    local num = BOSS_List[BOSS_ID[playerId + 1]][3]
    local delayTime = BOSS_List[BOSS_ID[playerId + 1]][4]
    local monArr = {}
    AddArrAny(Shop_BOSS_ARR, monArr)
    --[[ if(1 == num) then
        ShopBOSS_Create(pos_arr_monster_start[0], 0, monArr)
        return
    end ]]
    if(0 >= delayTime) then
        delayTime = 0.1
    end
    local timer = CreateTimer()
    TimerStart(timer, delayTime, true, ShopBOSS_show_timer_Handler)
    local index = AddArrAny(Shop_Boss_Delay_Timer, timer)
    Shop_Boss_Delay_PlayerIndex[index] = playerId
    Shop_Boss_Delay_Count[index] = 0
    Shop_Boss_Delay_MaxCount[index] = num
    Shop_Boss_Delay_MonArr[index] = monArr
end

-- local function init_shop_BOSS(playerId)
--     local num = BOSS_List[BOSS_ID[playerId + 1]][3]
--     local delayTime = BOSS_List[BOSS_ID[playerId + 1]][4]
--     local monArr = {}
--     AddArrAny(Shop_BOSS_ARR, monArr)
--     --[[ if(1 == num) then
--         ShopBOSS_Create(pos_arr_monster_start[0], 0, monArr)
--         return
--     end ]]
--     if(0 >= delayTime) then
--         delayTime = 0.1
--     end
--     local timer = CreateTimer()
--     TimerStart(timer, delayTime, true, ShopBOSS_show_timer_Handler)
--     local index = AddArrAny(Shop_Boss_Delay_Timer, timer)
--     Shop_Boss_Delay_PlayerIndex[index] = playerId
--     Shop_Boss_Delay_Count[index] = 0
--     Shop_Boss_Delay_MaxCount[index] = num
--     Shop_Boss_Delay_MonArr[index] = monArr
-- end

local function ShopBOSS_show_Handler0()
    init_shop_BOSS(0)
end
local function ShopBOSS_show_Handler1()
    init_shop_BOSS(1)
end
local function ShopBOSS_show_Handler2()
    init_shop_BOSS(2)
end
local function ShopBOSS_show_Handler3()
    init_shop_BOSS(3)
end

function ShopBOSS_Clear()
    DisplayTextToAll("|cffffcc00当前为54波，挑战商店以及对应的单位已经全部消失|r", 10)
    HideBossshop()
    for i, arr in pairs(Shop_BOSS_ARR) do
        for n, m in pairs(arr) do
            if(0 < GetUnitState(m, UNIT_STATE_LIFE)) then
                DeadToRemoveUnitAndTrig(m)
                RemoveUnit(m)
            end
        end
    end
end

local function ShopBOSS_Cd_Ok(player)
    local playerID = GetPlayerId(player)
    challengFlag[playerID + 1] = 0
    DisplayTextToPlayer(player, 0, 0, "|cffffcc00----------------挑战商店冷却完成！----------------|r")
    DisplayTextToPlayer(player, 0, 0, "|cffffcc00----------------挑战商店冷却完成！----------------|r")
    DisplayTextToPlayer(player, 0, 0, "|cffffcc00----------------挑战商店冷却完成！----------------|r")
end

function ShopBOSS_show(playerId, id, lv)
    local player = Player(playerId)
    BOSS_ID[playerId + 1] = id
    BOSS_LV[playerId + 1] = lv
    DisplayTextToAll("|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00开启了挑战：|r|cFFF00000" .. BOSS_List[id][1] .. "|r|cffffcc00将在10秒后出现......|r", 10)
    --刀圈秋季本 挑战极限
    Mall_ActivityTask_Update_Autumn(player,5, 1)
    if(0 == playerId) then
        delayTimeRunFunc(ShopBOSS_show_Handler0, 10)
    elseif(1 == playerId) then
        delayTimeRunFunc(ShopBOSS_show_Handler1, 10)
    elseif(2 == playerId) then
        delayTimeRunFunc(ShopBOSS_show_Handler2, 10)
    elseif(3 == playerId) then
        delayTimeRunFunc(ShopBOSS_show_Handler3, 10)
    end
    --cd快好了伐条消息
    if nil == CDTimeCur_Players[playerId] then
        CDTimeCur_Players[playerId] = 1
    end
    delayTimeRunFunc( ShopBOSS_Cd_Ok, CDTime * CDTimeCur_Players[playerId], {player})
end

local Artifact_Flag = {0,0,0,0}
Shop_BOSS_Item_Arr = {
    GetId('i264'),
    GetId('i266'),
    GetId('i268'),
    GetId('i269'),
    GetId('i271'),
    GetId('i277'),
    GetId('i281'),
    GetId('i301'),
    GetId('i335'),
    GetId('i336'),
}
local function ShopBOSS_Reset_Item(shop)
    for i,v in pairs(Shop_BOSS_Item_Arr) do
        RemoveItemFromStock(shop, v)
    end
end

function ShopBOSS_Reward(unit)
    for i, arr in pairs(Shop_Boss_Delay_MonArr) do
        if(-1 ~= IsInTable(unit, arr)) then
            return
        end
    end
    local flag = 1
    for i, arr in pairs(Shop_BOSS_ARR) do
        if(-1 ~= IsInTable(unit, arr)) then
            flag = 0
            for n, m in pairs(arr) do
                if(m ~= unit and 0 < GetUnitState(m, UNIT_STATE_LIFE)) then
                    flag = 2
                    break
                end
            end
            break
        end
    end
    if(0 < flag) then
        return
    end
    local index = -1
    local strK = ""
    if(-1 ~= IsInTable(unit, Mon_Mode1_0)) then
        index = 0
        strK = "A"
    elseif(-1 ~= IsInTable(unit, Mon_Mode1_1)) then
        index = 1
        strK = "B"
    elseif(-1 ~= IsInTable(unit, Mon_Mode1_2)) then
        index = 2
        strK = "C"
    elseif(-1 ~= IsInTable(unit, Mon_Mode1_3)) then
        index = 3
        strK = "D"
    end
    local player = Player(index)
    local unitID = GetUnitTypeId(unit)
    if(-1 == IsInTable(index, Player_Index_Arr)) then
        return
    end
    local monName = GetUnitName(unit)

    local addNum = 0 
    --新年活动
    -- if(GetId('m501') == unitID  or GetId('m502') == unitID or GetId('m503') == unitID) then
    --     if(GetId('m501') == unitID ) then 
    --         addNum = GetRandomInt(30, 120)
    --     elseif(GetId('m502') == unitID ) then
    --         addNum = GetRandomInt(100, 260)
    --     elseif(GetId('m503') == unitID) then
    --         addNum = GetRandomInt(240, 400)
    --     end
    --     DZAPI_ACT_SCORE_SET(player, addNum)
    --     DisplayTextToAll("|cffffcc00挑战成功：" .. strK .. "出口的" .. monName .. "被击败，玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00获得|r|cffEE7621" .. addNum .. "|cffffcc00点新年积分|r" , 5) 
    --     return
    -- end
    
    if(GetId('m501') == unitID or GetId('m511') == unitID or GetId('m521') == unitID or GetId('m531') == unitID or GetId('m541') == unitID or GetId('m551') == unitID or GetId('m561') == unitID or GetId('m571') == unitID or GetId('m591') == unitID or GetId('m601') == unitID) then
        SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + 3000)
        DisplayTextToAll("|cffffcc00挑战成功：" .. strK .. "出口的" .. monName .. "被击败，玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00获得|r|cffEE76213000|r|cffffcc00金币|r", 5)
    elseif(GetId('m502') == unitID or GetId('m512') == unitID or GetId('m522') == unitID or GetId('m532') == unitID or GetId('m542') == unitID or GetId('m552') == unitID or GetId('m562') == unitID or GetId('m572') == unitID or GetId('m592') == unitID or GetId('m602') == unitID) then
        SetPlayerState( player, PLAYER_STATE_RESOURCE_LUMBER, GetPlayerState(player, PLAYER_STATE_RESOURCE_LUMBER) + 300)
        DisplayTextToAll("|cffffcc00挑战成功：" .. strK .. "出口的" .. monName .. "被击败，玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00获得|r|cffEE7621300|r|cffffcc00木材|r", 5)
    elseif(GetId('m503') == unitID or GetId('m513') == unitID or GetId('m523') == unitID or GetId('m533') == unitID or GetId('m543') == unitID or GetId('m553') == unitID or GetId('m563') == unitID or GetId('m573') == unitID or GetId('m593') == unitID or GetId('m603') == unitID) then
        local itemID = ''
        local itemName = ''
        if(GetId('m513') == unitID) then
            itemID = 'i264'
            itemName = '|cffEE7621神能宝石|r'
        elseif(GetId('m523') == unitID) then
            itemID = 'i266'
            itemName = '|cff00F5FF邪念法杖|r'
        elseif(GetId('m533') == unitID) then
            itemID = 'i268'
            itemName = '|cff00F5FF刺客之刃|r'
        elseif(GetId('m543') == unitID) then
            itemID = 'i269'
            itemName = '|cff00F5FF鱼人鳞甲|r'
        elseif(GetId('m553') == unitID) then
            itemID = 'i271'
            itemName = '|cff00F5FF战争指挥官的旗帜|r'
        elseif(GetId('m563') == unitID) then
            itemID = 'i277'
            itemName = '|cff00F5FF琥珀净瓶|r'
        elseif(GetId('m573') == unitID) then
            itemID = 'i281'
            itemName = '|cff00F5FF冥火诅咒|r'
        elseif(GetId('m503') == unitID) then
           --[[  itemID = 'i301'
            itemName = '|cff00F5FF海神三叉戟|r' ]]
            itemID = 'i335'
            itemName = '|cff00F5FF三元重戟|r'
        elseif(GetId('m593') == unitID) then
            itemID = 'i336'
            itemName = '|cff00F5FF提尔的祝福神像|r'
        elseif(GetId('m603') == unitID) then
            itemID = 'i301'
            itemName = '|cff00F5FF海神三叉戟|r'
        end
        if('' == itemID) then
            return
        end
        ShopBOSS_Reset_Item(Player_BOSS_Shop[index + 1])
        AddItemToStock(Player_BOSS_Shop[index + 1], GetId(itemID), 1, 1)
        DisplayTextToAll("|cffffcc00挑战成功：" .. strK .. "出口的" .. monName .. "被击败，玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00的挑战商店里解锁了新道具：|r" .. itemName .. "", 5)
        
        --刀圈夏季本 神器收藏
        local PlayerId = GetConvertedPlayerId(player)
        if(PlayerId == 1)then
            Artifact_Flag[PlayerId] = Artifact_Flag[PlayerId] + 1
            if(2 == Artifact_Flag[PlayerId])then
                Mall_ActivityTask_Update_Summer(player,8, 1)
            end
        elseif(PlayerId == 2)then
            Artifact_Flag[PlayerId] = Artifact_Flag[PlayerId] + 1
            if(2 == Artifact_Flag[PlayerId])then
                Mall_ActivityTask_Update_Summer(player,8, 1)
            end
        elseif(PlayerId == 3)then
            Artifact_Flag[PlayerId] = Artifact_Flag[PlayerId] + 1
            if(2 == Artifact_Flag[PlayerId])then
                Mall_ActivityTask_Update_Summer(player,8, 1)
            end
        elseif(PlayerId == 4)then
            Artifact_Flag[PlayerId] = Artifact_Flag[PlayerId] + 1
            if(2 == Artifact_Flag[PlayerId])then
                Mall_ActivityTask_Update_Summer(player,8, 1)
            end
        end

    end
end 

--------------------------------------------挑战商店具体逻辑
local function BOSSShopTrrigger(shop )
	local trig = CreateTrigger()
	TriggerRegisterUnitEvent( trig, shop, EVENT_UNIT_SELL_ITEM )
    TriggerAddCondition(trig, Condition(Item_BOSSShop_Buy))
end

function ShowBossshop()
	ShowUnit( BOSS_shop, true )
	ShowUnit( Player_BOSS_Shop[1], true )
	ShowUnit( Player_BOSS_Shop[2], true )
	ShowUnit( Player_BOSS_Shop[3], true )
    ShowUnit( Player_BOSS_Shop[4], true )
    DisplayTextToAll("|cFF66CD00挑战商店（地图中间）已经开放，挑战BOSS可以获得丰厚奖励！|r", 5)
    RemoveUnit(BOSS_shop_Flag)
    DestroyTextTag(Text_BOSS_shop1)
end

function HideBossshop()
	ShowUnit( BOSS_shop, false )
	ShowUnit( Player_BOSS_Shop[1], false )
	ShowUnit( Player_BOSS_Shop[2], false )
	ShowUnit( Player_BOSS_Shop[3], false )
	ShowUnit( Player_BOSS_Shop[4], false )
end
-- 0 1 2 3  J512 ~ J522
--japi.EXSetAbilityDataString(japi.EXGetUnitAbility(unitObj.unit, GetId(skillID)), 1, 218, SetTextColor("消耗金币："..skillObj.Datas[3]).."|n类型：装备类|n"..LoadStr(Jglobals.HSTB, Jglobals.TB_TYPE_ITEM_USERDESC, GetId(ChoseID)))

--考虑增加一个天赋 挑战商店CD减少的
local function SetChallengeCD(shop, playerID)
    if nil == CDTimeCur_Players[playerID] then
        CDTimeCur_Players[playerID] = 1
    end
    for key, value in pairs(BossShop_Data) do
        japi.EXSetAbilityState(japi.EXGetUnitAbility(shop, key), 1, CDTime * CDTimeCur_Players[playerID])
    end
end

local function getPlayerIDToShop(shop)
    local playerID= -1
    if Player_BOSS_Shop[1] == shop then
        playerID = 0
    elseif Player_BOSS_Shop[2] == shop then
        playerID = 1
    elseif Player_BOSS_Shop[3] == shop then
        playerID = 2
    elseif Player_BOSS_Shop[4] == shop then
        playerID = 3
    end
    return playerID
end
function ChallengeShop.UseSkill(shop, skillID)
    local playerID = getPlayerIDToShop(shop)
    if playerID < 0 then
        return
    end
    if -1 == IsInTable(playerID, Player_Index_Arr) then
        delayTimeRunFunc(function (shop, skillID)
            japi.EXSetAbilityState(japi.EXGetUnitAbility(shop, skillID), 1, 1)
        end, 0.1, {shop, skillID})
        return
    end
    if 1 == challengFlag[playerID + 1] then
        return
    end
    if nil == BossShop_Data[skillID] then
        return
    end
    local skillData = BossShop_Data[skillID]
    
    challengFlag[playerID + 1] = 1
    if nil == skillData["Player_".. playerID] then
        skillData["Player_".. playerID] = 0
    end 
    skillData["Player_".. playerID] = skillData["Player_".. playerID] + 1 
    ShopBOSS_show(playerID, skillData.id, skillData["Player_".. playerID])
    --删掉这个技能
    if skillData["Player_".. playerID] >= 3 then
        UnitRemoveAbility( shop, skillID)
    else
        japi.EXSetAbilityDataString(japi.EXGetUnitAbility(shop, skillID), playerID + 1, 218, skillData["Ubertip_"..(skillData["Player_".. playerID] + 1)])        
    end
    delayTimeRunFunc(SetChallengeCD, 0.01, {shop, playerID})
end

local function ShopBOSS_Init(shop,skillLv)
    local playerID = GetPlayerId(GetOwningPlayer(shop))
   -- UnitRemoveAbility( shop, GetId("J501"))
    local skillID = ""
    local value = {}
    for index = 1, 10 do
        skillID = GetId("J5"..(index + 10))
        value = BossShop_Data[skillID]
        art = value.Art
        name = value.Tip
        ubertip = value.Ubertip
        UnitAddAbility(shop, skillID)
        SetUnitAbilityLevel(shop, skillID, skillLv)
        japi.EXSetAbilityDataString(japi.EXGetUnitAbility(shop, skillID), 1, 204, value.Art)
        japi.EXSetAbilityDataString(japi.EXGetUnitAbility(shop, skillID), skillLv, 215, value.Tip)
        japi.EXSetAbilityDataString(japi.EXGetUnitAbility(shop, skillID), skillLv, 218, value.Ubertip_1)
    end
end

function ChallengeShop.Init()
    	--挑战商店
	BOSS_shop = CreateUnit(Player(PLAYER_NEUTRAL_PASSIVE), GetId('w018'), 0, -900, 270)
	local BOSS_shop_temp_0 = CreateUnit(Player(PLAYER_NEUTRAL_PASSIVE), GetId('w019'), 0, -900, 270)
	local BOSS_shop_temp_1 = CreateUnit(Player(PLAYER_NEUTRAL_PASSIVE), GetId('w019'), 0, -900, 270)
	local BOSS_shop_temp_2 = CreateUnit(Player(PLAYER_NEUTRAL_PASSIVE), GetId('w019'), 0, -900, 270)
	local BOSS_shop_temp_3 = CreateUnit(Player(PLAYER_NEUTRAL_PASSIVE), GetId('w019'), 0, -900, 270)
    Player_BOSS_Shop = {BOSS_shop_temp_0, BOSS_shop_temp_1, BOSS_shop_temp_2, BOSS_shop_temp_3}

    ShopBOSS_Init(BOSS_shop_temp_0, 1)
    ShopBOSS_Init(BOSS_shop_temp_1, 2)
    ShopBOSS_Init(BOSS_shop_temp_2, 3)
    ShopBOSS_Init(BOSS_shop_temp_3, 4)
    BOSSShopTrrigger(BOSS_shop_temp_0)
    BOSSShopTrrigger(BOSS_shop_temp_1)
    BOSSShopTrrigger(BOSS_shop_temp_2)
    BOSSShopTrrigger(BOSS_shop_temp_3)

    ShowUnit( BOSS_shop, false )
	ShowUnit( BOSS_shop_temp_0, false )
	ShowUnit( BOSS_shop_temp_1, false )
	ShowUnit( BOSS_shop_temp_2, false )
    ShowUnit( BOSS_shop_temp_3, false )
    
    --挑战商店（半透明状态）
    BOSS_shop_Flag = CreateUnit(Player(PLAYER_NEUTRAL_PASSIVE), GetId('w026'), 0, -900, 270)
    SetUnitVertexColor(BOSS_shop_Flag, PercentTo255(255), PercentTo255(255), PercentTo255(255), PercentTo255(50))
    Text_BOSS_shop1 = CreateTextTagUnitBJ("|cffffcc0011波后开启|r", BOSS_shop_Flag, -300, 12, PercentTo255(255), PercentTo255(255), PercentTo255(255), PercentTo255(200))
    
    i298_Init()
end

function Item_BossShop_Choose(shop, player)
    if(shop ~= BOSS_shop) then
        return
    end

    if(GetLocalPlayer() == player) then
        ClearSelection()
        SelectUnit(Player_BOSS_Shop[GetPlayerId(player) + 1], true)
    end
end

local JX_shop = nil
local z020_Arr = {0,0,0,0}


local function JXBOSS_Create(playerId, MonUnit)
    local locA = pos_arr_monster_start[playerId]
    local locB = GetRectCenter(pos_arr_monster_path[playerId])

    local monster = CreateUnitAtLoc(Player(11), MonUnit, locA, 0)
    SetUnitUserData(monster, tonumber("10050" .. playerId))

    SetUnitState( monster, UNIT_STATE_MAX_MANA, GetUnitState(monster, UNIT_STATE_MAX_MANA) * (DZAPI_GetPlayer_jxboss1(Player(playerId)) * 0.2 + 1 ))
    SetUnitState( monster, UNIT_STATE_MANA,     GetUnitState(monster, UNIT_STATE_MAX_MANA) )

    SetUnitState( monster, UNIT_STATE_MAX_LIFE, GetUnitState(monster, UNIT_STATE_MAX_LIFE) * (DZAPI_GetPlayer_jxboss1(Player(playerId)) * 0.2 + 1 ))
    SetUnitState( monster, UNIT_STATE_LIFE,     GetUnitState(monster, UNIT_STATE_MAX_LIFE))
	RemoveGuardPosition(monster)
    IssuePointOrderLoc(monster, "move", locB)
    CreateDamageTrig(monster, playerId)
    RemoveLocation(locB)
    UnitSetUsesAltIcon(monster, true)
    monster = nil
end


local function Item_jxshop_Buy( )
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local player = GetOwningPlayer(unit)
    local itemID = GetItemTypeId(GetSoldItem())
    local playerID = GetPlayerId(player)
    RemoveItem(GetSoldItem())
    if(nil == unit) then
        return
    end
    if(itemID == GetId('z020')) then
        if nil == z020_Arr[playerID+1] or 0 ~= z020_Arr[playerID+1] then
            DisplayTextToPlayer(player, 0, 0, "|cFFF00000每局只能挑战一次毁灭守卫。|r")
            return
        end
        z020_Arr[playerID+1] = z020_Arr[playerID+1] + 1
        DisplayTextToPlayer(player, 0, 0, "|cFFF00000毁灭守卫已出现，请尽快击杀。|r")
        --刷毁灭守卫
        JXBOSS_Create(playerID, GetId('m409'))
    end
end

local function JXShopTrrigger(shop)
	local trig = CreateTrigger()
	TriggerRegisterUnitEvent( trig, shop, EVENT_UNIT_SELL_ITEM )
    TriggerAddCondition(trig, Condition(Item_jxshop_Buy))
end

function JX_Shop_Init()
	JX_shop = CreateUnit(Player(PLAYER_NEUTRAL_PASSIVE), GetId('w032'), -300, -900, 270)
	JXShopTrrigger(JX_shop)
end


