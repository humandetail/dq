--最强个人
RANK_ONE_PLAYER = {
	StringHash("F1选手"),
	StringHash("周哥吖丶"),
	StringHash("吉尓伽美什"),
	StringHash("肖二吉"),
	StringHash("骚气分你一半"),
	-- StringHash("WorldEdit"),
}
--最强团队
RANK_TEAM_PLAYER = {
	StringHash("唐宋元明清丿"),
	StringHash("周哥吖丶"),
	StringHash("行欢丶"),
	StringHash("远安丶"),
	StringHash("仙柒丶"),
	StringHash("你就给我火暴"),
	StringHash("肖二吉"),
	StringHash("汤源"),
	StringHash("肖三怒跨白虎"),
	-- StringHash("WorldEdit"),
}

--最强打金
RANK_GOLD_PLAYER = {
	StringHash("F1选手"),
	StringHash("周哥吖丶"),
	StringHash("吉尓伽美什"),
	StringHash("肖二吉"),
	-- StringHash("WorldEdit"),
}

-- 最强打金称号玩家：
-- 孙悟空        	无尽大佬ぃ封神
-- 幽鬼        		肖二吉
-- 屠夫        		陈故事
-- 撼地神牛        	F1选手
-- 火女        		不变的承若
-- 最强打金伤害玩家：
-- 剑圣        		过往月落烽烟长
-- 伐木机        	是心动的感觉
-- 宙斯        		蓝蓝蓝丶晚风

-- 最强打金：
-- 表妹别这样丶			火女       
-- PowerZeroFive		幽鬼        
-- 肖二吉				屠夫        
-- 最强打金伤害：
-- 精神小伙黄利彬		末日      
-- 茨朩童子				圣堂

-- 最强打金：
-- 远安丶				火女       
-- PowerZeroFive		幽鬼        
-- 老子有低保巛			屠夫
-- F1选手				撼地神牛
-- 哎呀！坏人			灵魂守卫
-- 最强打金伤害：
-- 精神小伙黄利彬		牛头人酋长
-- 沈傲君				圣堂
-- 唐宋元明清丿			魅惑魔女

--对应的特效
RANK_GOLD_PLAYER_EFF = {
	-- [StringHash("远安丶")] = "R770",
	-- [StringHash("PowerZeroFive")] = "R771",
	-- [StringHash("老子有低保巛")] = "R772",
	-- [StringHash("F1选手")] = "R773",
	-- [StringHash("哎呀！坏人")] = "R774",
	-- [StringHash("精神小伙黄利彬")] = "R775",
	-- [StringHash("沈傲君")] = "R776",
	-- [StringHash("唐宋元明清丿")] = "R777",
	-- [StringHash("WorldEdit")] = "R777"
}

--测试员称号
TEST_PLAYER = {
	StringHash("达文西rpg"),
	StringHash("丶九亿少女的梦"),
	StringHash("遗忘大大"),
	StringHash("小定洋"),
	StringHash(	"zado1991"),
	StringHash("无尽大佬ぃ沈鑫"),
	StringHash("南瓜饼"),
	StringHash(	"桥边歌唱的小姑娘"),
	StringHash("Star—大猪"),
	StringHash("窗神"),
	StringHash("北海中清柠的名优"),
	StringHash("烟花留末丶"),
	StringHash("远坂丶凛"),
	StringHash("ZzzzzzzzzZ灬丶"),
	StringHash(	"大家叫我达文西"),
	StringHash("可爱的达文西"),
	StringHash("－忆"),
	StringHash("单骑行万里过千山"),
	StringHash("无尽大佬ぃ青城"),
	StringHash("芽儿喵"),
	StringHash("清笑无忧可好"),
	StringHash("小乔流水人嫁"),
	StringHash("心若磐石人非草木"),
	StringHash("好看的橘子哥哥唷"),
	StringHash("借钱不还达文西"),
	StringHash("肃天行"),
	StringHash("赌仙丶葫芦娃"),
	StringHash("小魔仙oho"),
	StringHash("打残达文西"),
	StringHash("虎牙白嫖君"),
	StringHash("卡比兽的小黑粉"),
	StringHash("收割达文西"),
	StringHash("苏菲夜用防侧漏"),
	StringHash("谜团去哪了"),
	StringHash("达文西赢红包"),
	StringHash("书言先生"),
	StringHash("追风少年布莱克"),
	StringHash("倘倘倘若丶")
}

--吃鸡比赛
EatJi_PLAYER = {
	StringHash("浊酒倾心魂萦梦绕"),
	StringHash("无尽大佬ぃ影魔"),
	StringHash("无尽大佬ぃ夜蝶"),
	StringHash("无尽大佬ぃ夜年"),
	StringHash("无尽大佬雨悸"),
	StringHash("这辈子都不可能守"),
	StringHash("志凌云"),
	StringHash("叶丶逐风"),
	StringHash("秦政政"),
	StringHash("无尽大佬ぃ斩敌"),
	StringHash("凭什么天天五换一"),
	StringHash("无尽大佬ぃ止戈"),
	StringHash("无尽大佬ぃ絮影"),
	StringHash("a。啊"),
	StringHash("至尊丶as"),
	StringHash("无尽大佬ぃ白佰"),
	StringHash("踏碎无知"),
	StringHash("佛渡凡人3"),
	StringHash("HH丶Karas"),
	StringHash("雨新777"),
	StringHash("唐宋元明清丿"),
	StringHash("dragon丶Z"),
	StringHash("无尽大佬ぃ魅影"),
	StringHash("单殺任何人"),
	StringHash("ZzzzzzzzzZ灬丶"),
	StringHash("野驴啊宝鸡"),
	StringHash("无尽大佬ぃ鸽子"),
	StringHash("Graspx"),
	StringHash("梦到梦不完的梦"),
	StringHash("桥边歌唱的小姑娘"),
	StringHash("兵斗者皆阵列前行"),
}

--补偿本子
BC_BZ_PLAYER = {

}

--刷道具给机会
ITEM_RESET_PLAYERS = {

}

--开局补偿道具
BC_ITEM_OPEN_GAME = {
}



--封号
RESET_Players = {

}

function CheckPlayerDataSave()
	for i,v in pairs(RANK_ONE_PLAYER) do
		SaveBoolean(Jglobals.HSTB, Jglobals.RANK_ONE_PLAYER, StringHash(v), true)
	--	DisplayTextToForce(GetPlayersAll(), StringHash(v))
	end

	for i,v in pairs(RANK_TEAM_PLAYER) do
		SaveBoolean(Jglobals.HSTB, Jglobals.RANK_TEAM_PLAYER, StringHash(v), true)
	--	DisplayTextToForce(GetPlayersAll(), StringHash(v))
	end

	for i,v in pairs(RANK_GOLD_PLAYER) do
		SaveBoolean(Jglobals.HSTB, Jglobals.RANK_GOLD_PLAYER, StringHash(v), true)
	--	DisplayTextToForce(GetPlayersAll(), StringHash(v))
	end

	for i,v in pairs(TEST_PLAYER) do
		SaveBoolean(Jglobals.HSTB, Jglobals.TEST_PLAYER, StringHash(v), true)
	--	DisplayTextToForce(GetPlayersAll(), StringHash(v))
	end

	for i,v in pairs(EatJi_PLAYER) do
		SaveBoolean(Jglobals.HSTB, Jglobals.EatJi_PLAYER, StringHash(v), true)
	--	DisplayTextToForce(GetPlayersAll(), StringHash(v))
	end
end

function CheckPlayerDataLoad(player)
	local playerName = GetPlayerName(player)
	local playerNum = StringHash(playerName)
    local attiredData = AttiredData.GetAttiredDataByID(GetPlayerId(player))

	if (-1 ~= IsInTable(playerNum, RANK_ONE_PLAYER)) then
		AddPlayerTechResearched( player, GetId('k702'), 1 )
		attiredData.attr[1] = attiredData.attr[1] + 20
		attiredData.attr[2] = attiredData.attr[2] + 20
		attiredData.attr[3] = attiredData.attr[3] + 20
	end

	if (-1 ~= IsInTable(playerNum, RANK_TEAM_PLAYER)) then
		AddPlayerTechResearched( player, GetId('k703'), 1 )
		attiredData.attr[1] = attiredData.attr[1] + 20
		attiredData.attr[2] = attiredData.attr[2] + 20
		attiredData.attr[3] = attiredData.attr[3] + 20
	end

	if (-1 ~= IsInTable(playerNum, RANK_GOLD_PLAYER)) then
		AddPlayerTechResearched( player, GetId('k708'), 1 )
	end

	if (-1 ~= IsInTable(playerNum, TEST_PLAYER)) then
		AddPlayerTechResearched( player, GetId('k705'), 1 )
	end

	if (-1 ~= IsInTable(playerNum, EatJi_PLAYER)) then
		AddPlayerTechResearched( player, GetId('k724'), 1 )
	end
--[[ 	if true == LoadBoolean(Jglobals.HSTB, Jglobals.RANK_ONE_PLAYER, StringHash(playerName)) then 
		AddPlayerTechResearched( player, GetId('k702'), 1 )
	end

	if true == LoadBoolean(Jglobals.HSTB, Jglobals.RANK_TEAM_PLAYER, StringHash(playerName)) then 
		AddPlayerTechResearched( player, GetId('k703'), 1 )
	end

	if true == LoadBoolean(Jglobals.HSTB, Jglobals.RANK_GOLD_PLAYER, StringHash(playerName)) then 
		AddPlayerTechResearched( player, GetId('k708'), 1 )
	end
	
	if true == LoadBoolean(Jglobals.HSTB, Jglobals.TEST_PLAYER, StringHash(playerName)) then
		AddPlayerTechResearched( player, GetId('k705'), 1 )
	end

	if true == LoadBoolean(Jglobals.HSTB, Jglobals.EatJi_PLAYER, StringHash(playerName)) then
		AddPlayerTechResearched( player, GetId('k724'), 1 )
	end ]]
	--340
	if(340 <= DZAPI_GetPlayerOld_One_Endless(player)) then
		AddPlayerTechResearched( player, GetId('k731'), 1 )
	end
	--325
	if(325 <= DZAPI_GetPlayerOld_Team_Endless(player)) then
		AddPlayerTechResearched( player, GetId('k732'), 1 )
	end
	if(40 <= DZAPI_GetPlayerOld_Abyss(player)) then
		AddPlayerTechResearched( player, GetId('k709'), 1 )
	end
	if(100 <= DZAPI_GetPlayerLv(player)) then
		AddPlayerTechResearched( player, GetId('k713'), 1 )
	end
	if(60 <= DZAPI_GetPlayerLv(player)) then
		AddPlayerTechResearched( player, GetId('k712'), 1 )
	end
	if(30 <= DZAPI_GetPlayerLv(player)) then
		AddPlayerTechResearched( player, GetId('k711'), 1 )
	end
	if(15 <= DZAPI_GetPlayerLv(player)) then
		AddPlayerTechResearched( player, GetId('k721'), 1 )
	end
	if(10 <= DZAPI_GetPlayerLv(player)) then
		AddPlayerTechResearched( player, GetId('k720'), 1 )
	end
	if(5 <= DZAPI_GetPlayerLv(player)) then
		AddPlayerTechResearched( player, GetId('k718'), 1 )
	end
end