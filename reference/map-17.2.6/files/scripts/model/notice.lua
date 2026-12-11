local Notice_content = {
    "箭塔、献祭塔、霜冻之塔（工人直接建造）可以帮助你撑过开局没有好塔的局面。",
    "工人天赋记得选择，可以让你战斗力更强。",
    "大家可以交换所需要的塔来解锁英雄塔技能“变强资格”。",
    "任务（F9）里面有游戏所有的指令，了解它们能让你在游戏中更方便高效。",
    "要记得随时领取福利哦（工人技能）。",
    "英雄塔的三围可以直接影响到英雄塔的伤害，具体请看属性面板。",
    "挑战商店出的BOSS在个人模式下是不受到其他玩家的伤害的",
    "有些N塔升满会出乎意料。",
    "BOSS会随机携带一个影响全图的光环，请尽快打败他。",
    "幻影刺客的技能“恩赐解脱”是不能秒杀金币（福利怪）的。",
    "如无特殊说明，一般召唤物的攻击力都会与英雄全属性相关。",
    "指令-Gold可以查询到炼金术士、末日使者等英雄获取到的额外金币。",
    "积分商店中存在可用积分兑换的SSR英雄，每周轮换更新，轮换顺序可以在F9中查看。"
}
local Notice_index = 1
local function Notice_time_rate()
    local content = "|cffffcc00小提示：" .. Notice_content[Notice_index] .. "|r"
    DisplayTextToAll(content, 5)
    Notice_index = Notice_index + 1
    if(#Notice_content < Notice_index) then
        local timer = GetExpiredTimer()
        DestroyTimer(timer)
    end
end

function Notice_InitNotice( )
    local timer = CreateTimer()
    TimerStart(timer, 250, true, Notice_time_rate)
end

