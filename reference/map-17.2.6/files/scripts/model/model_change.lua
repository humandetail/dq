local Model_Skill_Arr = {
    {GetId("S002"), "k101", "R002", 1},--皮肤技能，皮肤科技，添加给英雄的技能（效果为直接替换单位），1皮肤2光环3翅膀4称号5装饰
    {GetId("S003"), "k102", "R003", 1},
    {GetId("S004"), "k103", "R004", 1},
    {GetId("S005"), "k104", "R005", 1},
    {GetId("S006"), "k105", "R006", 1},
    {GetId("S007"), "k106", "R007", 1},
    {GetId("S008"), "k107", "R008", 1},
    {GetId("S009"), "k108", "R009", 1},
    {GetId("S012"), "k112", "R012", 1},
    {GetId("S013"), "k113", "R013", 1},
    {GetId("S014"), "k114", "R014", 1},
    {GetId("S022"), "k122", "R022", 1},
    {GetId("S532"), "k532", "R532", 2},
    {GetId("S533"), "k533", "R533", 2},
    {GetId("S534"), "k534", "R534", 2},
    {GetId("S032"), "k132", "R032", 1},
    {GetId("S033"), "k133", "R033", 1},
    {GetId("S042"), "k135", "R042", 1},
    {GetId("S043"), "k143", "R043", 1},
    {GetId("S052"), "k136", "R052", 1},
    {GetId("S535"), "k535", "R535", 2},
    {GetId("S536"), "k552", "R536", 2},
    {GetId("S602"), "k536", "R602", 3},
    {GetId("S603"), "k538", "R603", 3},
    {GetId("S537"), "k537", "R537", 2},
    {GetId("S539"), "k539", "R539", 2},
    {GetId("S540"), "k540", "R540", 2},
    {GetId("S062"), "k137", "R062", 1},
    {GetId("S072"), "k138", "R072", 1},
    {GetId("S073"), "k149", "R073", 1},
    {GetId("S082"), "k139", "R082", 1},
    {GetId("S092"), "k140", "R092", 1},
    {GetId("S093"), "k141", "R093", 1},
    {GetId("S102"), "k142", "R102", 1},
    {GetId("S112"), "k146", "R112", 1},
    {GetId("S122"), "k147", "R122", 1},
    {GetId("S132"), "k148", "R132", 1},
    {GetId("S142"), "k150", "R142", 1},
    {GetId("S143"), "k161", "R143", 1},
    {GetId("S152"), "k151", "R152", 1},
    {GetId("S162"), "k152", "R162", 1},
    {GetId("S172"), "k153", "R172", 1},
    {GetId("S182"), "k154", "R182", 1},
    {GetId("S202"), "k144", "R202", 1},
    {GetId("S212"), "k157", "R212", 1},
    {GetId("S302"), "k145", "R302", 1},
    {GetId("S702"), "k702", "R702", 4},
    {GetId("S703"), "k703", "R703", 4},
    {GetId("S704"), "k704", "R704", 4},
    {GetId("S705"), "k705", "R705", 4},
    {GetId("S010"), "k109", "R010", 1},
    {GetId("S511"), "k110", "R511", 1},
    {GetId("S512"), "k111", "R512", 1},
    {GetId("S513"), "k162", "R513", 1},
    {GetId("S514"), "k166", "R514", 1},
    {GetId("S515"), "k170", "R515", 1},
    {GetId("S706"), "k706", "R706", 4},
    {GetId("S707"), "k707", "R707", 4},
    {GetId("S604"), "k541", "R604", 3},
    {GetId("S605"), "k542", "R605", 3},
    {GetId("S606"), "k547", "R606", 3},
    {GetId("S607"), "k550", "R607", 3},
    {GetId("S192"), "k155", "R192", 1},
    {GetId("S193"), "k156", "R193", 1},
    {GetId("S542"), "k200", "R542", 1},
    {GetId("S547"), "k199", "R547", 1},
    {GetId("S543"), "k543", "R543", 2},
    {GetId("S549"), "k549", "R549", 2},
    {GetId("S544"), "k544", "R544", 2},
    {GetId("S545"), "k201", "R545", 1},
    {GetId("S708"), "k708", "R708", 4},
    {GetId("S709"), "k709", "R709", 4},
    {GetId("S222"), "k158", "R222", 1},
    {GetId("S232"), "k159", "R232", 1},
    {GetId("S242"), "k160", "R242", 1},
    {GetId("S252"), "k163", "R252", 1},
    {GetId("S262"), "k164", "R262", 1},
    {GetId("S272"), "k545", "R272", 1},
    {GetId("S273"), "k204", "R273", 1},
    {GetId("S274"), "k285", "R274", 1},
    {GetId("S332"), "k203", "R332", 1},
    {GetId("S711"), "k711", "R711", 4},
    {GetId("S712"), "k712", "R712", 4},
    {GetId("S713"), "k713", "R713", 4},
    {GetId("S720"), "k720", "R720", 4},
    {GetId("S721"), "k721", "R721", 4},
    {GetId("S718"), "k718", "R718", 4},
    {GetId("S546"), "k546", "R546", 2},
    {GetId("S044"), "k165", "R044", 1},
    {GetId("S282"), "k167", "R282", 1},
    {GetId("S292"), "k168", "R292", 1},
    {GetId("S312"), "k169", "R312", 1},
    {GetId("S548"), "k548", "R548", 2},
    {GetId("S322"), "k202", "R322", 1},
    {GetId("S516"), "k171", "R516", 1},
    {GetId("S342"), "k172", "R342", 1},
    {GetId("S715"), "k715", "R715", 4},
    {GetId("S719"), "k719", "R719", 4},
    {GetId("S517"), "k173", "R517", 1},
    {GetId("S518"), "k177", "R518", 1},
    {GetId("S608"), "k551", "R608", 3},
    {GetId("S352"), "k174", "R352", 1},
    {GetId("S362"), "k175", "R362", 1},
    {GetId("S372"), "k176", "R372", 1},
    {GetId("S382"), "k178", "R382", 1},
    {GetId("S553"), "k553", "R553", 2},
    {GetId("S392"), "k179", "R392", 1},
    {GetId("S900"), "k180", "R900", 5},
    {GetId("S901"), "k181", "R901", 5},
    {GetId("S609"), "k554", "R609", 3},
    {GetId("S722"), "k722", "R722", 4},
    {GetId("S402"), "k182", "R402", 1},
    {GetId("S519"), "k183", "R519", 1},
    {GetId("S412"), "k184", "R412", 1},
    {GetId("S610"), "k555", "R610", 3},
    {GetId("S550"), "k205", "R550", 1},
    {GetId("S556"), "k556", "R556", 2},
    {GetId("S413"), "k185", "R413", 1},
    {GetId("S393"), "k186", "R393", 1},
    {GetId("S902"), "k187", "R902", 5},
    {GetId("S903"), "k188", "R903", 5},
    {GetId("S422"), "k189", "R422", 1},
    {GetId("S432"), "k190", "R432", 1},
    {GetId("S442"), "k191", "R442", 1},
    {GetId("S538"), "k557", "R538", 2},
    {GetId("S452"), "k192", "R452", 1},
    {GetId("S462"), "k193", "R462", 1},
    {GetId("S520"), "k194", "R520", 1},
    {GetId("S472"), "k195", "R472", 1},
    {GetId("S103"), "k196", "R103", 1},
    {GetId("S482"), "k197", "R482", 1},
    {GetId("S173"), "k198", "R173", 1},
    {GetId("S492"), "k206", "R492", 1},
    {GetId("S502"), "k207", "R502", 1},
    {GetId("S521"), "k208", "R521", 1},
    {GetId("S723"), "k723", "R723", 4},
    {GetId("S522"), "k209", "R522", 1},
    {GetId("S557"), "k558", "R557", 2},
    {GetId("S551"), "k210", "R551", 1},
    {GetId("S904"), "k211", "R904", 5},
    {GetId("S562"), "k212", "R562", 1},
    {GetId("S203"), "k213", "R203", 1},
    {GetId("S113"), "k214", "R113", 1},
    {GetId("S572"), "k215", "R572", 1},
    {GetId("S582"), "k216", "R582", 1},
    {GetId("S592"), "k217", "R592", 1},
    {GetId("S593"), "k284", "R593", 1},
    {GetId("S611"), "k559", "R611", 3},
    {GetId("S724"), "k724", "R724", 4},
    {GetId("S523"), "k218", "R523", 1},
    {GetId("S802"), "k219", "R802", 1},
    {GetId("S812"), "k220", "R812", 1},
    {GetId("S725"), "k725", "R725", 4},
    {GetId("S822"), "k221", "R822", 1},
    {GetId("S832"), "k222", "R832", 1},
    {GetId("S063"), "k223", "R063", 1},
    {GetId("S524"), "k224", "R524", 1},
    {GetId("S552"), "k560", "R552", 2},
    {GetId("S842"), "k225", "R842", 1},
    {GetId("S494"), "k226", "R494", 1},
    {GetId("S726"), "k726", "R726", 4},
    {GetId("S728"), "k728", "R728", 4},
    {GetId("S496"), "k227", "R496", 1},
    {GetId("S525"), "k228", "R525", 1},
    {GetId("S498"), "k229", "R498", 1},
    {GetId("S612"), "k561", "R612", 3},
    {GetId("S558"), "k562", "R558", 2},
    {GetId("S403"), "k230", "R403", 1},
    {GetId("S243"), "k231", "R243", 1},
    {GetId("S423"), "k232", "R423", 1},
    {GetId("S500"), "k233", "R500", 1},
    {GetId("S554"), "k234", "R554", 1},
    {GetId("S905"), "k235", "R905", 5},
    {GetId("S504"), "k236", "R504", 1},
    {GetId("S506"), "k237", "R506", 1},
    {GetId("S526"), "k238", "R526", 1},
    {GetId("S727"), "k727", "R727", 4},
    {GetId("S508"), "k239", "R508", 1},
    {GetId("S510"), "k266", "R510", 1},
    {GetId("S564"), "k267", "R564", 1},
    {GetId("S555"), "k563", "R555", 2},
    {GetId("S527"), "k240", "R527", 1},
    {GetId("S528"), "k242", "R528", 1},
    {GetId("S751"), "k241", "R751", 1},
    {GetId("S529"), "k243", "R529", 1},
    {GetId("S631"), "k244", "R631", 2},
    {GetId("S632"), "k245", "R632", 1},
    {GetId("S633"), "k246", "R633", 1},
    {GetId("S634"), "k247", "R634", 3},
    {GetId("S636"), "k248", "R635", 1},
    {GetId("S638"), "k249", "R636", 1},
    {GetId("S640"), "k250", "R637", 1},
    {GetId("S643"), "k251", "R638", 1},
    {GetId("S645"), "k252", "R639", 1},
    --黑鸟赛季皮肤
    {GetId("S646"), "k253", "R640", 1},
    --刀圈2周年称号刀圈两周年
    {GetId("S647"), "k254", "R641", 4},
    --第十赛季限定光环
    {GetId("S648"), "k255", "R642", 2},
    --克蕾雅
    {GetId("S649"), "k256", "R643", 1},
    --修补匠皮肤
    {GetId("S651"), "k257", "R651", 1},
    --屠夫皮肤
    {GetId("S653"), "k258", "R653", 1},
    --第十一赛季限定光环
    {GetId("S654"), "k259", "R654", 2},
    --弧光赛季皮肤
    {GetId("S655"), "k260", "R655", 1},
    --灵魂少女
    {GetId("S657"), "k261", "R657", 1},
    --冰魄皮肤
    {GetId("S614"), "k564", "R614", 1},
    --第十二赛季限定光环
    {GetId("S660"), "k262", "R660", 2},
    {GetId("S661"), "k263", "R661", 1},
    {GetId("S663"), "k264", "R663", 2},
    {GetId("S665"), "k265", "R665", 1},
    --刀圈3周年称号
    {GetId("S668"), "k268", "R668", 4},
    --西海剑侍
    {GetId("S669"), "k269", "R669", 1},
    --玉兔东升
    {GetId("S670"), "k270", "R670", 1},
    --血蹄者
    {GetId("S566"), "k271", "R566", 1},
    --丧尸来袭-十四赛季皮肤
    {GetId("S672"), "k272", "R672", 1},
    --十四赛季限定光环
    {GetId("S673"), "k273", "R673", 2},
    --寒冰剑士
    {GetId("S674"), "k274", "R674", 1},
    --魔法少女
    {GetId("S675"), "k275", "R675", 1},
    --第十四赛季荣耀个人称号 一夫当关
    {GetId("S729"), "k704", "R729", 4},
    --第十四赛季荣耀团队称号 风华绝代
    {GetId("S730"), "k706", "R730", 4},
    --明日奈
    {GetId("S676"), "k276", "R676", 1},
    --亡灵领主
    {GetId("S568"), "k277", "R568", 1},
    --冥界亚龙(幽暝古龙)
    {GetId("S570"), "k278", "R570", 1},
    --第十五赛季荣耀个人称号 决胜千里
    {GetId("S731"), "k729", "R731", 4},
    --第十五赛季荣耀团队称号 天选之人
    {GetId("S732"), "k730", "R732", 4},
    --十五赛季限定光环
    {GetId("S677"), "k279", "R677", 2},
    --十五赛季皮肤-森林庇护
    {GetId("S679"), "k280", "R679", 1},
    --冰霜谜团（谜团）
    {GetId("S680"), "k281", "R644", 1},
    --十六赛季限定光环
    {GetId("S681"), "k282", "R681", 2},
    --至尊宝（孙悟空）
    {GetId("S682"), "k283", "R682", 1},
    --巾帼英雄(幻影刺客)
    {GetId("S574"), "k286", "R574", 1},
    --十七赛季限定光环
    {GetId("S683"), "k287", "R683", 2},
    --弑神者（殁境神蚀者）
    {GetId("S684"), "k288", "R684", 1},
    --第十七赛季荣耀个人称号 输出机器
    {GetId("S733"), "k731", "R733", 4},
    --第十七赛季荣耀团队称号 战无不胜
    {GetId("S734"), "k732", "R734", 4},

    {GetId("S850"), "k289", "R850", 1},
    {GetId("S851"), "k290", "R851", 1},
    {GetId("S852"), "k292", "R852", 1},
}
--抽奖装饰
local Model_Score_Arr = {
    {"工人1", "S003"},
    {"工人2", "S002"},
    {"工人3", "S004"},
    {"斯温1", "S012"},
    {"斧王1", "S032"},
    {"工人4", "S007"},
    {"中秋光环", "S533"},
    {"工人5", "S008"},
    {"十一光环", "S535"},
    {"利爪熊将", "S062"},
    {"幻灵亡师", "S072"},
    {"克劳德", "S092"},
    {"桔梗", "S043"},
    {"赛季光环1", "S537"},
    {"深海暴徒", "S202"},
    {"恶灵骑士", "S302"},
    {"丛林之半神", "S122"},
    {"六芒星", "S532"},
    {"百鬼夜行", "S013"},
    {"赛季光环2", "S539"},
    {"哥布林杀手", "S142"},
    {"无双魅影", "S152"},
    {"犬夜叉", "S014"},
    {"玛法里奥", "S172"},
    {"情报窃取者", "S182"},
    {"火焰领主", "S212"},
    {"赛季光环3", "S544"},
    {"铁血将军", "S242"},
    
    {"暗礁守卫", "S143"},
    {"伊利丹", "S006"},
    {"希尔瓦娜斯", "S272"},
    {"赛季光环4", "S546"},
    {"武圣", "S044"},
    {"黑曜御灵者", "S292"},
    {"红袍贤者", "S312"},
    {"赛季光环5", "S548"},
    {"恐惧之主", "S322"},
    {"新月骑士", "S342"},
    {"七夕称号", "S715"},
    {"变体漩涡", "S352"},
    {"寒霜领主", "S362"},
    {"烈焰之鳞", "S372"},
    {"赛季光环6", "S536"},
    {"十一称号", "S719"},
    {"炼狱魔王", "S382"},
    {"星光点点", "S901"},
    {"矮人轰炸机", "S402"},
    {"刀圈一周年", "S722"},
    {"勇士雷克萨", "S442"},
    {"赛季光环7", "S538"},
    {"哪吒三太子", "S452"},
    {"冰晶凤凰", "S472"},
    {"圣诞老人", "S521"},
    {"圣诞称号", "S723"},
    {"霜炎之魄", "S522"},
    {"鬼武烈焰", "S812"},

    {"炎雷闪魄", "S822"},
    {"暗鸦萨满", "S832"},
    {"新春快乐", "S707"},
    {"拍拍拳师", "S063"},
    {"赛季光环8", "S552"},
    {"冰域狼王", "S842"},
    {"暗夜女神", "S494"},
    {"寒狱刺客", "S496"},
    {"冰骨箭神", "S504"},
    {"三藏法师", "S506"},
    {"暗黑小魔女", "S508"},
    {"赛季光环9", "S555"},
    {"海滩丽影", "S751"},
    {"荣誉之证", "S647"},
    {"紫晶放逐者", "S646"},
    {"赛季光环10", "S648"},
    {"刀圈两周年", "S647"},
    {"机械地精", "S651"},
    {"赛季光环11", "S654"},
    {"阴阳双子", "S655"},
    {"极寒幽魂", "S614"},
    {"赛季光环12", "S660"},
    {"森林灾劫", "S661"},
    {"赛季光环13", "S663"},
    {"魅魔女王", "S665"},
    {"刀圈三周年", "S668"},
    {"丧尸来袭", "S672"},
    {"赛季光环14", "S673"},
    {"赛季光环15", "S677"},
    {"森林庇护", "S679"},
    {"冰霜谜团", "S680"},
    {"赛季光环16", "S681"},
    {"至尊宝", "S682"},
    {"赛季光环17", "S683"},
    {"弑神者", "S684"},
    {"ikun", "S852"},
}

local Model_Unit_Aura = {"", "", "", ""}
local Model_Unit_ChiBang = {"", "", "", ""}
local Model_Unit_ChengHao = {"", "", "", ""}
local Model_Unit_ZhuangShi = {"", "", "", ""}

local function Shop_Model_update( itemname, upgradeName )
    if(CheckPlayerHasShopItem(0, itemname)) then
        AddPlayerTechResearched( Player(0), GetId(upgradeName), 1 )
    end
    if(CheckPlayerHasShopItem(1, itemname)) then
        AddPlayerTechResearched( Player(1), GetId(upgradeName), 1 )
    end
    if(CheckPlayerHasShopItem(2, itemname)) then
        AddPlayerTechResearched( Player(2), GetId(upgradeName), 1 )
    end
    if(CheckPlayerHasShopItem(3, itemname)) then
        AddPlayerTechResearched( Player(3), GetId(upgradeName), 1 )
    end
end

local function Shop_Model_update4( itemname1,itemname2,itemname3,itemname4, upgradeName )
    if(CheckPlayerHasShopItem(0, itemname1) and CheckPlayerHasShopItem(0, itemname2) and CheckPlayerHasShopItem(0, itemname3) and CheckPlayerHasShopItem(0, itemname4)) then
        AddPlayerTechResearched( Player(0), GetId(upgradeName), 1 )
    end
    if(CheckPlayerHasShopItem(1, itemname1) and CheckPlayerHasShopItem(1, itemname2) and CheckPlayerHasShopItem(1, itemname3) and CheckPlayerHasShopItem(1, itemname4)) then
        AddPlayerTechResearched( Player(1), GetId(upgradeName), 1 )
    end
    if(CheckPlayerHasShopItem(2, itemname1) and CheckPlayerHasShopItem(2, itemname2) and CheckPlayerHasShopItem(2, itemname3) and CheckPlayerHasShopItem(2, itemname4)) then
        AddPlayerTechResearched( Player(2), GetId(upgradeName), 1 )
    end
    if(CheckPlayerHasShopItem(3, itemname1) and CheckPlayerHasShopItem(3, itemname2) and CheckPlayerHasShopItem(3, itemname3) and CheckPlayerHasShopItem(3, itemname4)) then
        AddPlayerTechResearched( Player(3), GetId(upgradeName), 1 )
    end
end

function Get_Model_Upgrade(key)
    for i,v in pairs(Model_Score_Arr) do
        if(v[1] == key) then
            return v[2]
        end
    end
    return nil
end

function Get_Model_Index_By_Upgrade(upgrade)
    for i,v in pairs(Model_Score_Arr) do
        if(v[2] == upgrade) then
            return i
        end
    end
end

function Model_Check_Enable()
    local i = 0
    local id = ""
    local index = 0
    local upgrade = ""
    local nameList = ""
    local player = Player(0)
    
    if(GetPlayerController(player) == MAP_CONTROL_USER and GetPlayerSlotState(player) == PLAYER_SLOT_STATE_PLAYING) then
        i = 0
        while(nil ~= Jglobals.ScoreSkin_Player_0[i] and "" ~= Jglobals.ScoreSkin_Player_0[i]) do
            nameList = Jglobals.ScoreSkin_Player_0[i]
            i = i + 1
            for id in string.gmatch(nameList, "%d+") do
                index = S2I(id)
                if(nil ~= index and "" ~= index and nil ~= Model_Score_Arr[index]) then
                    upgrade = Model_Upgrade_Check(GetId(Model_Score_Arr[index][2]))
                    if("" ~= upgrade) then
                        AddPlayerTechResearched( player, GetId(upgrade), 1 )
                    end
                end
            end
        end
    end
    
    player = Player(1)
    if(GetPlayerController(player) == MAP_CONTROL_USER and GetPlayerSlotState(player) == PLAYER_SLOT_STATE_PLAYING) then
        i = 0
        while(nil ~= Jglobals.ScoreSkin_Player_1[i] and "" ~= Jglobals.ScoreSkin_Player_1[i]) do
            nameList = Jglobals.ScoreSkin_Player_1[i]
            i = i + 1
            for id in string.gmatch(nameList, "%d+") do
                index = S2I(id)
                if(nil ~= index and "" ~= index and nil ~= Model_Score_Arr[index]) then
                    upgrade = Model_Upgrade_Check(GetId(Model_Score_Arr[index][2]))
                    if("" ~= upgrade) then
                        AddPlayerTechResearched( player, GetId(upgrade), 1 )
                    end
                end
            end
        end
    end
    
    player = Player(2)
    if(GetPlayerController(player) == MAP_CONTROL_USER and GetPlayerSlotState(player) == PLAYER_SLOT_STATE_PLAYING) then
        i = 0
        while(nil ~= Jglobals.ScoreSkin_Player_2[i] and "" ~= Jglobals.ScoreSkin_Player_2[i]) do
            nameList = Jglobals.ScoreSkin_Player_2[i]
            i = i + 1
            for id in string.gmatch(nameList, "%d+") do
                index = S2I(id)
                if(nil ~= index and "" ~= index and nil ~= Model_Score_Arr[index]) then
                    upgrade = Model_Upgrade_Check(GetId(Model_Score_Arr[index][2]))
                    if("" ~= upgrade) then
                        AddPlayerTechResearched( player, GetId(upgrade), 1 )
                    end
                end
            end
        end
    end
    
    player = Player(3)
    if(GetPlayerController(player) == MAP_CONTROL_USER and GetPlayerSlotState(player) == PLAYER_SLOT_STATE_PLAYING) then
        i = 0
        while(nil ~= Jglobals.ScoreSkin_Player_3[i] and "" ~= Jglobals.ScoreSkin_Player_3[i]) do
            nameList = Jglobals.ScoreSkin_Player_3[i]
            i = i + 1
            for id in string.gmatch(nameList, "%d+") do
                index = S2I(id)
                if(nil ~= index and "" ~= index and nil ~= Model_Score_Arr[index]) then
                    upgrade = Model_Upgrade_Check(GetId(Model_Score_Arr[index][2]))
                    if("" ~= upgrade) then
                        AddPlayerTechResearched( player, GetId(upgrade), 1 )
                    end
                end
            end
        end
    end
    --[[ if(GetPlayerController(player) == MAP_CONTROL_USER and GetPlayerSlotState(player) == PLAYER_SLOT_STATE_PLAYING) then
        i = 0
        while(nil ~= Jglobals.Model_List_3[i]) do
            id = Jglobals.Model_List_3[i] 
            if(nil ~= id and "" ~= id) then
                if(id ~= Model_Score_Arr[i + 1][2]) then
                    if(-1 ~= IsInTable(GetPlayerName(player), ITEM_RESET_PLAYERS)) then
                        SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 904 )
                        break
                    end
                    DisplayTextToPlayer(player, 0, 0, "|cffffcc00系统私聊：系统检测到您刷过道具或积分，已经给你自动锁住所有道具，请找群管理解除，如果判定下次还有类似违规行为直接封号处理！|r")
                    break
                end
                upgrade = Model_Upgrade_Check(GetId(id))
                if("" ~= upgrade) then
                    AddPlayerTechResearched( player, GetId(upgrade), 1 )
                end
            end
            i = i + 1
        end
    end ]]
    
    --AddPlayerTechResearched( Player(0), GetId('k105'), 1 )
    Shop_Model_update("SHOPITEM02", "k104")
    Shop_Model_update("SHOPITEM04", "k122")
    Shop_Model_update("SHOPITEM05", "k133")
    Shop_Model_update("SHOPITEM06", "k534")
    Shop_Model_update("SHOPITEM07", "k135")
    Shop_Model_update("SHOPITEM08", "k139")
    Shop_Model_update("SHOPITEM08", "k180")
    Shop_Model_update("SHOPITEM09", "k136")
    Shop_Model_update("SHOPITEM11", "k141")
    Shop_Model_update("SHOPITEM12", "k108")
    Shop_Model_update("SHOPITEM13", "k142")
    Shop_Model_update("SHOPITEM14", "k536")
    Shop_Model_update("SHOPITEM15", "k146")
    Shop_Model_update("SHOPITEM16", "k109")
    Shop_Model_update("SHOPITEM17", "k538")
    Shop_Model_update("SHOPITEM19", "k148")
    Shop_Model_update("SHOPITEM20", "k149")
    Shop_Model_update("SHOPITEM21", "k707")
    Shop_Model_update("SHOPITEM22", "k540")
    Shop_Model_update("SHOPITEM23", "k152")
    Shop_Model_update("SHOPITEM24", "k155")
    Shop_Model_update("SHOPITEM25", "k110")
    Shop_Model_update("SHOPITEM26", "k111")
    Shop_Model_update("SHOPITEM27", "k158")
    --末日机甲
    Shop_Model_update("SHOPITEM28", "k159")
    --低语者
    Shop_Model_update("SHOPITEM29", "k201")
    --工人皮肤 泰可梨梨
    Shop_Model_update("SHOPITEM30", "k162")
    --烈焰星辰翅膀
    Shop_Model_update("SHOPITEM31", "k542")
    --黑暗教徒
    Shop_Model_update("SHOPITEM32", "k163")
    --烈焰双刃
    Shop_Model_update("SHOPITEM33", "k164")
    --工人皮肤 圣剑使
    Shop_Model_update("SHOPITEM34", "k166")
    --工人翅膀 蔚蓝之翼
    Shop_Model_update("SHOPITEM35", "k547")
    --敌法皮肤 魔法终结者 
    Shop_Model_update("SHOPITEM37", "k167")
    --工人皮肤 尼梦
    Shop_Model_update("SHOPITEM38", "k170")
    --小黑皮肤 夜影游侠
    Shop_Model_update("SHOPITEM39", "k204")
    --工人皮肤 洋娃娃少女
    Shop_Model_update("SHOPITEM40", "k173")
    --工人翅膀 机甲之翼
    Shop_Model_update("SHOPITEM41", "k551")
    --工人皮肤 猫耳酱
    Shop_Model_update("SHOPITEM42", "k177")
    --幽鬼皮肤 幽萌鬼灵
    Shop_Model_update("SHOPITEM43", "k179")
    Shop_Model_update("SHOPITEM43", "k186")
    --工人光环 花团锦簇
    Shop_Model_update("SHOPITEM44", "k553")
    --工人翅膀 鎏金凤翼
    Shop_Model_update("SHOPITEM45", "k554")
    --工人皮肤 漫画酱
    Shop_Model_update("SHOPITEM47", "k183")
    --猛犸皮肤 紫晶守护者
    Shop_Model_update("SHOPITEM48", "k190")
    --蓝猫皮肤 雷电之灵
    Shop_Model_update("SHOPITEM51", "k193")
    --工人皮肤 时之少女
    Shop_Model_update("SHOPITEM54", "k194")
    --船长皮肤 驯鹿统帅
    Shop_Model_update("SHOPITEM55", "k196")
    --莱恩皮肤 麋鹿巫师
    Shop_Model_update("SHOPITEM56", "k197")
    --小鹿皮肤 麋鹿精灵
    Shop_Model_update("SHOPITEM57", "k206")
    --海民皮肤 雪橇矮人
    Shop_Model_update("SHOPITEM58", "k207")
    --火女皮肤 超能魔女
    Shop_Model_update("SHOPITEM59", "k217")   
    --刚背皮肤 紫金兽王
    Shop_Model_update("SHOPITEM60", "k216")   
    --工人称号 大吉大利
    Shop_Model_update("SHOPITEM61", "k724")  
    --工人皮肤 紫姬
    Shop_Model_update("SHOPITEM62", "k218") 
    --祈求者皮肤 卧龙
    Shop_Model_update("SHOPITEM63", "k219") 
    --工人皮肤 小凛
    Shop_Model_update("SHOPITEM67", "k224")
    --工人皮肤 功夫小熊猫
    Shop_Model_update("SHOPITEM68", "k228")
    --虚空皮肤 虚空行者
    Shop_Model_update("SHOPITEM70", "k229")  
    --工人皮肤 花嫁
    Shop_Model_update("SHOPITEM71", "k238")
    --沙王皮肤
    Shop_Model_update("SHOPITEM75", "k251")  
    --工人称号 我是萌新
    Shop_Model_update("SHOPITEM72", "k727")

    --工人皮肤 月华
    Shop_Model_update("SHOPITEM73", "k240")

    --工人皮肤 妖梦
    Shop_Model_update("SHOPITEM74", "k242")

    --工人皮肤 克蕾雅
    Shop_Model_update("SHOPITEM77", "k256")

    --工人皮肤 灵魂少女
    Shop_Model_update("SHOPITEM82", "k261")

    --"SHOPITEM80"  屠夫
    --"SHOPITEM81"  屠夫皮肤
    Shop_Model_update("SHOPITEM81", "k258")

    --火女皮肤 君焰言灵
    Shop_Model_update("SHOPITEM84", "k284")

    --工人皮肤 婚纱雏田
    Shop_Model_update("SHOPITEM85", "k289")

    --工人皮肤 猫耳剑士
    Shop_Model_update("SHOPITEM86", "k290")

    --特权道具 人口极限
    Shop_Model_update("SHOPITEM87", "k291")

    Shop_Model_update("DZACT01", "k105")
    Shop_Model_update("DZACT02", "k532")
    --先知皮肤 圣诞先知
    Shop_Model_update4("SHOPITEM55","SHOPITEM56","SHOPITEM57","SHOPITEM58","k198")

    --天外飞仙（圣堂刺客）
    Shop_Model_update("BOXITEM021", "k266")
    --恶魔领主（灵魂守卫）
    Shop_Model_update("BOXITEM022", "k267")
    --西海剑侍（工人）
    Shop_Model_update("BOXITEM026", "k269")
    --玉兔东升（能量圈）
    Shop_Model_update("BOXITEM027", "k270")
    --血蹄者（牛头人酋长）
    Shop_Model_update("BOXITEM033", "k271")
    --魔法少女（工人）
    Shop_Model_update("BOXITEM034", "k275")
    --寒冰剑士（工人）
    Shop_Model_update("BOXITEM035", "k274")
    --明日奈（工人）
    Shop_Model_update("BOXITEM041", "k276")
    --亡灵领主（地狱领主）
    Shop_Model_update("BOXITEM043", "k277")
    --冥界亚龙（幽暝古龙）
    Shop_Model_update("BOXITEM045", "k278")
    --小黑皮肤 夏日一凉
    Shop_Model_update("BOXITEM050", "k285")
    --巾帼英雄（幻影刺客）
    Shop_Model_update("BOXITEM053", "k286")
    
    for u, v in pairs(Player_Build_Unit) do
        if(nil ~= v) then
            UnitAddAbility(v, GetId("S001"))
            UnitAddAbility(v, GetId("S531"))
            UnitAddAbility(v, GetId("S601"))
            UnitAddAbility(v, GetId("S701"))
            UnitMakeAbilityPermanent(v, true, GetId("S531"))
            UnitMakeAbilityPermanent(v, true, GetId("S601"))
            UnitMakeAbilityPermanent(v, true, GetId("S532"))
            UnitMakeAbilityPermanent(v, true, GetId("S533"))
            UnitMakeAbilityPermanent(v, true, GetId("S534"))
            UnitMakeAbilityPermanent(v, true, GetId("S553"))
            UnitMakeAbilityPermanent(v, true, GetId("S535"))
            UnitMakeAbilityPermanent(v, true, GetId("S536"))
            UnitMakeAbilityPermanent(v, true, GetId("S602"))
            UnitMakeAbilityPermanent(v, true, GetId("S537"))
            UnitMakeAbilityPermanent(v, true, GetId("S603"))
            UnitMakeAbilityPermanent(v, true, GetId("S701"))
            UnitMakeAbilityPermanent(v, true, GetId("S702"))
            UnitMakeAbilityPermanent(v, true, GetId("S703"))
            UnitMakeAbilityPermanent(v, true, GetId("S704"))
            UnitMakeAbilityPermanent(v, true, GetId("S705"))
            UnitMakeAbilityPermanent(v, true, GetId("S539"))
            UnitMakeAbilityPermanent(v, true, GetId("S540"))
            UnitMakeAbilityPermanent(v, true, GetId("S706"))
            UnitMakeAbilityPermanent(v, true, GetId("S707"))
            UnitMakeAbilityPermanent(v, true, GetId("S604"))
            UnitMakeAbilityPermanent(v, true, GetId("S605"))
            UnitMakeAbilityPermanent(v, true, GetId("S606"))
            UnitMakeAbilityPermanent(v, true, GetId("S607"))
            UnitMakeAbilityPermanent(v, true, GetId("S543"))
            UnitMakeAbilityPermanent(v, true, GetId("S708"))
            UnitMakeAbilityPermanent(v, true, GetId("S709"))
            UnitMakeAbilityPermanent(v, true, GetId("S544"))
            UnitMakeAbilityPermanent(v, true, GetId("S711"))
            UnitMakeAbilityPermanent(v, true, GetId("S712"))
            UnitMakeAbilityPermanent(v, true, GetId("S713"))
            UnitMakeAbilityPermanent(v, true, GetId("S718"))
            UnitMakeAbilityPermanent(v, true, GetId("S546"))
            UnitMakeAbilityPermanent(v, true, GetId("S710"))
            UnitMakeAbilityPermanent(v, true, GetId("S548"))
            UnitMakeAbilityPermanent(v, true, GetId("S549"))
            UnitMakeAbilityPermanent(v, true, GetId("S999"))
            UnitMakeAbilityPermanent(v, true, GetId("S988"))
            UnitMakeAbilityPermanent(v, true, GetId("S715"))
            UnitMakeAbilityPermanent(v, true, GetId("S723"))
            UnitMakeAbilityPermanent(v, true, GetId("S720"))
            UnitMakeAbilityPermanent(v, true, GetId("S721"))
            UnitMakeAbilityPermanent(v, true, GetId("S608"))
            UnitMakeAbilityPermanent(v, true, GetId("S900"))
            UnitMakeAbilityPermanent(v, true, GetId("S901"))
            UnitMakeAbilityPermanent(v, true, GetId("S609"))
            UnitMakeAbilityPermanent(v, true, GetId("S722"))
            UnitMakeAbilityPermanent(v, true, GetId("S610"))
            UnitMakeAbilityPermanent(v, true, GetId("S556"))
            UnitMakeAbilityPermanent(v, true, GetId("S902"))
            UnitMakeAbilityPermanent(v, true, GetId("S903"))
            UnitMakeAbilityPermanent(v, true, GetId("S538"))
            UnitMakeAbilityPermanent(v, true, GetId("S557"))
            UnitMakeAbilityPermanent(v, true, GetId("S904"))
            UnitMakeAbilityPermanent(v, true, GetId("S611"))
            UnitMakeAbilityPermanent(v, true, GetId("S724"))
            UnitMakeAbilityPermanent(v, true, GetId("S997"))
            UnitMakeAbilityPermanent(v, true, GetId("S987"))
            UnitMakeAbilityPermanent(v, true, GetId("S725"))
            UnitMakeAbilityPermanent(v, true, GetId("S726"))
            UnitMakeAbilityPermanent(v, true, GetId("S727"))
            UnitMakeAbilityPermanent(v, true, GetId("S552"))
            UnitMakeAbilityPermanent(v, true, GetId("S996"))
            UnitMakeAbilityPermanent(v, true, GetId("S612"))
            UnitMakeAbilityPermanent(v, true, GetId("S634"))
            UnitMakeAbilityPermanent(v, true, GetId("S558"))
            UnitMakeAbilityPermanent(v, true, GetId("S905"))
            UnitMakeAbilityPermanent(v, true, GetId("S555"))
            UnitMakeAbilityPermanent(v, true, GetId("S631"))
            UnitMakeAbilityPermanent(v, true, GetId("S647"))
            UnitMakeAbilityPermanent(v, true, GetId("S648"))
            UnitMakeAbilityPermanent(v, true, GetId("S654"))
            UnitMakeAbilityPermanent(v, true, GetId("S660"))
            UnitMakeAbilityPermanent(v, true, GetId("S663"))
            UnitMakeAbilityPermanent(v, true, GetId("S668"))
            UnitMakeAbilityPermanent(v, true, GetId("S673"))
            UnitMakeAbilityPermanent(v, true, GetId("S729"))
            UnitMakeAbilityPermanent(v, true, GetId("S730"))
            UnitMakeAbilityPermanent(v, true, GetId("S731"))
            UnitMakeAbilityPermanent(v, true, GetId("S732"))
            UnitMakeAbilityPermanent(v, true, GetId("S677"))
            UnitMakeAbilityPermanent(v, true, GetId("S733"))
            UnitMakeAbilityPermanent(v, true, GetId("S734"))
        end
    end
end

local boxskinID = {GetId('S542'), GetId('S545'), GetId('S547'), GetId('S550'), GetId('S551'), GetId('S554'), GetId('S632'), GetId('S670')}
local IconPermanenceID = {
    --翻页及图标
    "S803","S804","S805","S806","S807","S808","S809","S810","S813","S814",
    --力量英雄图标
    "S372","S202","S203","S112","S113","S032","S033","S044","S012","S013",
    "S014","S212","S102","S103","S302","S192","S193","S812","S242","S243",
    "S232","S842","S582","S432","S322","S442","S572","S382","S412","S413",
    "S472","S502","S500","S643","S566","S672","S568","S679",
    --敏捷英雄图标
    "S162","S042","S043","S062","S063","S152","S142","S143","S092","S093",
    "S342","S272","S273","S052","S182","S452","S282","S262","S402","S403",
    "S822","S352","S392","S393","S422","S423","S492","S494","S496","S498",
    "S504","S751","S655","S510","S564","S570","S682","S274","S574",
    --智力英雄图标
    "S082","S592","S122","S072","S073","S172","S173","S562","S022","S292",
    "S832","S222","S132","S252","S332","S522","S312","S362","S482","S462",
    "S802","S506","S508","S680","S649","S645","S646","S614","S593","S684",
}


function Model_Check(unit,value)
    if(IsBOX(unit) and -1 == IsInTable(value, boxskinID) )then
        return ""
    end
    if(IsBOX(unit) and -1 ~= IsInTable(value, boxskinID) )then
        for i,v in pairs(IconPermanenceID) do
            UnitMakeAbilityPermanent(unit, true, GetId(v))
        end
    end
    for i,v in pairs(Model_Skill_Arr) do
      if Model_Skill_Arr[i][1] == value then
        return Model_Skill_Arr[i][3]
      end
    end
    return ""
end

function Model_Upgrade_Check(value)
    for i,v in pairs(Model_Skill_Arr) do
      if Model_Skill_Arr[i][1] == value then
        return Model_Skill_Arr[i][2]
      end
    end
    return ""
end

function Model_Check_type(value)
    for i,v in pairs(Model_Skill_Arr) do
      if Model_Skill_Arr[i][1] == value then
        return Model_Skill_Arr[i][4]
      end
    end
    return ""
end

function Model_Change( unit, SkillId )
    local AbilityName = Model_Check(unit,SkillId)
    if("" == AbilityName) then
        return
    end
    
    if(IsUnitType(unit, UNIT_TYPE_HERO)) then
        for i = 0, 5, 1 do
            if(GetId(A_ITEM_ID) ~= GetItemTypeId(UnitItemInSlot(unit, i)) and GetId("i304") ~= GetItemTypeId(UnitItemInSlot(unit, i))) then
                UnitRemoveItemFromSlot(unit, i)
            end
        end
        local HeroStr = GetHeroStr(unit, false)
        local HeroAgi = GetHeroAgi(unit, false)
        local HeroInt = GetHeroInt(unit, false)
        local count = 10
        local playerID = GetPlayerId(GetOwningPlayer(unit))
        if(CheckPlayerHasShopItem(playerID, "SHOPITEM08") and CheckPlayerHasZanZhu(playerID))then
            count = 30
        end
        --皮肤增幅
		if CheckPlayerHasShopItem(playerID, "BOXITEM013") then
            count = count + 10
        end
        SetHeroStr( unit, HeroStr + count, true )
        SetHeroAgi( unit, HeroAgi + count, true )
        SetHeroInt( unit, HeroInt + count, true )
        if(-1 == IsInTable(unit, J003_Hero)) then
            Skill_BS_Still(unit)
        end
        --淘汰之刃斩杀增加血量换皮肤后扣除增加的血量
        --local index = IsInTable(unit, Tower_ALL)
     --[[    if(-1 ~= index and nil ~= A057_Count[index] and 0 < A057_Count[index]) then
            SetUnitState(unit, UNIT_STATE_MAX_LIFE, GetUnitState( unit, UNIT_STATE_MAX_LIFE) - A057_Count[index])
            SetUnitState( unit, UNIT_STATE_LIFE, GetUnitState( unit, UNIT_STATE_MAX_LIFE))
            A057_Count[index] = 0
        end ]]
        if(SkillId == GetId('S043')) then
         --[[    UnitAddAbility(unit, GetId('A098'))
            UnitRemoveAbility(unit, GetId('A098')) ]]
        elseif(SkillId == GetId('S042')) then
           --[[  UnitAddAbility(unit, GetId('A100'))
            UnitRemoveAbility(unit, GetId('A100')) ]]
        elseif(SkillId == GetId('S013')) then
            UnitAddAbility(unit, GetId('A120'))
            UnitRemoveAbility(unit, GetId('A120'))
        elseif(SkillId == GetId('S655')) then
            UnitAddAbility(unit, GetId('A356'))
            UnitRemoveAbility(unit, GetId('A356'))
        elseif(SkillId == GetId('S014')) then
            UnitAddAbility(unit, GetId('A129'))
            UnitRemoveAbility(unit, GetId('A129'))
        elseif(SkillId == GetId('S172')) then
            UnitAddAbility(unit, GetId('A131'))
            UnitRemoveAbility(unit, GetId('A131'))
        elseif(SkillId == GetId('S192')) then
            UnitAddAbility(unit, GetId('A140'))
            UnitRemoveAbility(unit, GetId('A140'))
        elseif(SkillId == GetId('S193')) then
            UnitAddAbility(unit, GetId('A144'))
            UnitRemoveAbility(unit, GetId('A144'))
        elseif(SkillId == GetId('S212')) then
            UnitAddAbility(unit, GetId('A150'))
            UnitRemoveAbility(unit, GetId('A150'))
        elseif(SkillId == GetId('S222')) then
            UnitAddAbility(unit, GetId('A177'))
            UnitRemoveAbility(unit, GetId('A177'))
        elseif(SkillId == GetId('S272')) then
            UnitAddAbility(unit, GetId('A185'))
            UnitRemoveAbility(unit, GetId('A185'))
        elseif(SkillId == GetId('S273')) then
            UnitAddAbility(unit, GetId('A212'))
            UnitRemoveAbility(unit, GetId('A212'))
        elseif(SkillId == GetId('S274')) then
            UnitAddAbility(unit, GetId('A212'))
            UnitRemoveAbility(unit, GetId('A212'))
        elseif(SkillId == GetId('S372')) then
            UnitAddAbility(unit, GetId('A240'))
            UnitRemoveAbility(unit, GetId('A240'))
        elseif(SkillId == GetId('S442')) then
            UnitAddAbility(unit, GetId('A251'))
            UnitRemoveAbility(unit, GetId('A251'))
        elseif(SkillId == GetId('S413')) then
            UnitAddAbility(unit, GetId('A253'))
            UnitRemoveAbility(unit, GetId('A253'))
        elseif(SkillId == GetId('S472')) then
            UnitAddAbility(unit, GetId('A264'))
            UnitRemoveAbility(unit, GetId('A264'))
        elseif(SkillId == GetId('S173')) then
            UnitAddAbility(unit, GetId('A272'))
            UnitRemoveAbility(unit, GetId('A272'))
        elseif(SkillId == GetId('S492')) then
            UnitAddAbility(unit, GetId('A275'))
            UnitRemoveAbility(unit, GetId('A275'))
        elseif(SkillId == GetId('S502')) then
            UnitAddAbility(unit, GetId('A277'))
            UnitRemoveAbility(unit, GetId('A277'))
        elseif(SkillId == GetId('S592')) then
            UnitAddAbility(unit, GetId('A280'))
            UnitRemoveAbility(unit, GetId('A280'))
        elseif(SkillId == GetId('S593')) then
            UnitAddAbility(unit, GetId('A403'))
            UnitRemoveAbility(unit, GetId('A403'))
        elseif(SkillId == GetId('S582')) then
            UnitAddAbility(unit, GetId('A282'))
            UnitRemoveAbility(unit, GetId('A282'))
        elseif(SkillId == GetId('S203')) then
            UnitAddAbility(unit, GetId('A284'))
            UnitRemoveAbility(unit, GetId('A284'))
        elseif(SkillId == GetId('S802')) then
            UnitRemoveAbility(unit, GetId('T501'))
            UnitRemoveAbility(unit, GetId('T502'))
            UnitRemoveAbility(unit, GetId('T503'))
            UnitRemoveAbility(unit, GetId('T504'))
            UnitRemoveAbility(unit, GetId('T505'))
            UnitRemoveAbility(unit, GetId('T506'))
            UnitRemoveAbility(unit, GetId('T507'))
            UnitRemoveAbility(unit, GetId('T508'))
            UnitRemoveAbility(unit, GetId('T509'))
        elseif(SkillId == GetId('S832')) then
            UnitAddAbility(unit, GetId('A305'))
            UnitRemoveAbility(unit, GetId('A305'))
        elseif(SkillId == GetId('S842')) then
            UnitAddAbility(unit, GetId('A310'))
            UnitRemoveAbility(unit, GetId('A310'))
        elseif(SkillId == GetId('S500')) then
            UnitAddAbility(unit, GetId('A329'))
            UnitRemoveAbility(unit, GetId('A329'))
        elseif(SkillId == GetId('S504')) then
            UnitAddAbility(unit, GetId('A332'))
            UnitRemoveAbility(unit, GetId('A332'))
        elseif(SkillId == GetId('S508')) then
            SetUnitFlyHeight( unit, 80, 0.00 )
        elseif(SkillId == GetId('S665')) then
            UnitAddAbility(unit, GetId('A387'))
            UnitRemoveAbility(unit, GetId('A387'))
        elseif(SkillId == GetId('S564')) then
            UnitAddAbility(unit, GetId('A389'))
            UnitRemoveAbility(unit, GetId('A389'))
        elseif(SkillId == GetId('S570')) then
            if Has_A_Item(unit) then
                delayTimeRunFunc(function(unit)
                    SetUnitState(unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) + 300 )
                    SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) + 300)
                end, 0.1, {unit})
            end
        end
    end
    --饰品
    if("R705" == AbilityName and StringHash("zado1991") == StringHash(GetPlayerName(GetOwningPlayer(unit)))) then
        AbilityName = "R714"
    end

    if "R708" == AbilityName then
        AbilityName = RANK_GOLD_PLAYER_EFF[StringHash(GetPlayerName(GetOwningPlayer(unit)))]
        if nil == AbilityName or "" == AbilityName then
            AbilityName = "R708"
        end
    end

    UnitAddAbility(unit, GetId(AbilityName))
    if(false == IsWorker(unit) and false == IsBOX(unit)) then
        return
    end
    local playerID = GetPlayerId(GetOwningPlayer(unit))
    if(2 == Model_Check_type(SkillId)) then
        --UnitRemoveAbility(unit, GetId("S031"))
        UnitMakeAbilityPermanent( unit, true, GetId(AbilityName) )
        local id = Model_Unit_Aura[playerID + 1]
        if(id == AbilityName) then
            return
        end
        if("" ~= id) then
            UnitRemoveAbility(unit, GetId(id))
        end
        Model_Unit_Aura[playerID + 1] = AbilityName
    elseif(3 == Model_Check_type(SkillId)) then
        UnitMakeAbilityPermanent( unit, true, GetId(AbilityName) )
        local id = Model_Unit_ChiBang[playerID + 1]
        if(id == AbilityName) then
            return
        end
        if("" ~= id) then
            UnitRemoveAbility(unit, GetId(id))
        end
        Model_Unit_ChiBang[playerID + 1] = AbilityName
    elseif(4 == Model_Check_type(SkillId)) then
        UnitMakeAbilityPermanent( unit, true, GetId(AbilityName) )
        local id = Model_Unit_ChengHao[playerID + 1]
        if(id == AbilityName) then
            return
        end
        if("" ~= id) then
            UnitRemoveAbility(unit, GetId(id))
        end
        Model_Unit_ChengHao[playerID + 1] = AbilityName
    elseif(5 == Model_Check_type(SkillId)) then
        UnitMakeAbilityPermanent( unit, true, GetId(AbilityName) )
        local id = Model_Unit_ZhuangShi[playerID + 1]
        if(id == AbilityName) then
            return
        end
        if("" ~= id) then
            UnitRemoveAbility(unit, GetId(id))
        end
        Model_Unit_ZhuangShi[playerID + 1] = AbilityName
    end
    --DisplayTextToAll( "|cffEE0000111|r"..AbilityName , 6 )
end

function BuChangPlayer()
    local key
    local player
    local scroeNum = 0
    for i, v in pairs(Player_Index_Arr) do
        player = Player(v)
        scroeNum = DZAPI_GetPlayerScroe(player)
        if StringHash("好看的橘子哥哥唷") == StringHash(GetPlayerName(player)) and scroeNum < 149000 then
            if 0 == v then 
                Jglobals.scoreNew0 = 50000
                SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 11 )
            elseif 1 == v then
                Jglobals.scoreNew1 = 50000
                SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 12 )
            elseif 2 == v then
                Jglobals.scoreNew2 = 50000
                SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 13 )
            elseif 3 == v then
                Jglobals.scoreNew3 = 50000
                SetPlayerState( Player(11), PLAYER_STATE_RESOURCE_GOLD, 14 )
            end
            if DZAPI_GetPlayerSkinPiece(player) < 2500 then
                DZAPI_Update_Skin_Piece(player, 2500)
            end

            for index,skinObj in pairs(Model_Score_Arr) do
                if (false == DZAPI_Has_Model(player, GetId(skinObj[2]))) then
                    DZAPI_Score_Buy_Forever_item(player, 0, skinObj[2])
                end
            end
        end
    end
end

function UnLockAllSkin(player)
    -- local player = Player(playerID)
    for key, value in pairs(Model_Skill_Arr) do
        AddPlayerTechResearched( player, GetId(value[2]), 1 )
    end
end
