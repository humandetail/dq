require "scripts.model.item.i115"
require "scripts.model.item.i119"
require "scripts.model.item.I167"
require "scripts.model.item.I168"
require "scripts.model.item.i131"
require "scripts.model.item.i132"
require "scripts.model.item.i133"
require "scripts.model.item.i134"
require "scripts.model.item.i149"
require "scripts.model.item.i153"
require "scripts.model.item.i173"
require "scripts.model.item.i184"
require "scripts.model.item.i202"
require "scripts.model.item.i204"
require "scripts.model.item.I207"
require "scripts.model.item.i211"
require "scripts.model.item.i219"
require "scripts.model.item.I226"
require "scripts.model.item.I227"
require "scripts.model.item.I228"
require "scripts.model.item.I234"
require "scripts.model.item.i237"
require "scripts.model.item.i238"
require "scripts.model.item.I247"
require "scripts.model.item.i246"
require "scripts.model.item.i258"
require "scripts.model.item.i262"
require "scripts.model.item.i263"
require "scripts.model.item.i267"
require "scripts.model.item.i272"
require "scripts.model.item.i274"
require "scripts.model.item.i276"
require "scripts.model.item.i278"
require "scripts.model.item.i279"
require "scripts.model.item.i284"
require "scripts.model.item.i288"
require "scripts.model.item.i297"
require "scripts.model.item.i298"
require "scripts.model.item.I440"
require "scripts.model.item.i292"
require "scripts.model.item.i322"
require "scripts.model.item.i302"
require "scripts.model.item.i316"
require "scripts.model.item.i318"
require "scripts.model.item.i325"
require "scripts.model.item.i329"
require "scripts.model.item.i330"
require "scripts.model.item.i332"
require "scripts.model.item.i281"
require "scripts.model.item.i452"
require "scripts.model.item.i007"
require "scripts.model.item.i008"
require "scripts.model.item.y005"
require "scripts.model.item.y007"
require "scripts.model.item.y009"
require "scripts.model.item.y013"
require "scripts.model.item.UpItemLevel"
require "scripts.model.item.i718_723"
require "scripts.model.item.yaoDaoUpgrade"
require "scripts.model.Live_Model"
require "scripts.model.Double_Modle"
require "scripts.model.item.BoxOpen"
require "scripts.model.item.ItemLock"
require "scripts.model.skill.A084"
require "scripts.model.skill.A105_106"
require "scripts.model.skill.A242"
require "scripts.model.skill.A248"
require "scripts.model.skill.P217"
require "scripts.model.ChooseHero"
--require "scripts.model.Shop_BOSS"
require "scripts.model.CardWeight"
require "scripts.model.New_year_activities"
local japi = require "jass.japi"
Item_Tower_SSR = {501, 515}
Item_Tower_SR = {551, 619}
Item_Tower_R = {651, 659}
Item_Tower_N = {701, 717}
--抽卡可以抽到的装备(N)
local Item_Equip_0 = {'i110','i106','i122','i117','i118','i125','i144','i176','i169','i170','i171','i172','i109','i105','i190','i101','i121','i175'}
--合成列表
local itemComList = {
    {GetId('i207'), GetId('i208'), GetId('i122')},
    {GetId('i135'), GetId('i139'), GetId('i140')},
    {GetId('i136'), GetId('i139'), GetId('i135')},
    {GetId('i137'), GetId('i139'), GetId('i136')},
    {GetId('i138'), GetId('i139'), GetId('i137')},
    {GetId('i129'), GetId('i104'), GetId('i130')},
    {GetId('i180'), GetId('i179'), GetId('i185')},
    {GetId('i181'), GetId('i180'), GetId('i185')},
    {GetId('i182'), GetId('i181'), GetId('i185')},
    {GetId('i183'), GetId('i182'), GetId('i185')},
    {GetId('i184'), GetId('i183'), GetId('i185')},
    {GetId('i186'), GetId('i176'), GetId('i187')},
    {GetId('i193'), GetId('i197'), GetId('i122')},
    {GetId('i194'), GetId('i197'), GetId('i193')},
    {GetId('i195'), GetId('i197'), GetId('i194')},
    {GetId('i196'), GetId('i197'), GetId('i195')},
    {GetId('i198'), GetId('i199'), GetId('i104')},
    {GetId('i204'), GetId('i205'), GetId('i126')},
    {GetId('i313'), GetId('i315'), GetId('i312')},
    {GetId('i314'), GetId('i315'), GetId('i313')},
    {GetId('i319'), GetId('i321'), GetId('i318')},
    {GetId('i320'), GetId('i321'), GetId('i319')},
    {GetId('i240'), GetId('i241'), GetId('i242')},
    {GetId('i249'), GetId('i243'), GetId('i244')},
    {GetId('i250'), GetId('i249'), GetId('i244')},
    {GetId('i251'), GetId('i245'), GetId('i246')},
    {GetId('i252'), GetId('i251'), GetId('i246')},
    {GetId('i253'), GetId('i247'), GetId('i248')},
    {GetId('i254'), GetId('i253'), GetId('i248')},
    {GetId('i256'), GetId('i257'), GetId('i175')},
    {GetId('i265'), GetId('i266'), GetId('i308')},
    {GetId('i332'), GetId('i333'), GetId('i153'), GetId('i119')},
    {GetId('i330'), GetId('i331'), GetId('i145'), GetId('i138')},
    {GetId('i238'), GetId('i239'), GetId('i101'), GetId('i190')},
    {GetId('i230'), GetId('i231'), GetId('i207'), GetId('i207')},
    {GetId('i302'), GetId('i303'), GetId('i204'), GetId('i123')},
    {GetId('i217'), GetId('i216'), GetId('i186'), GetId('i160')},
    {GetId('i213'), GetId('i211'), GetId('i212'), GetId('i117')},
    {GetId('i209'), GetId('i210'), GetId('i115'), GetId('i198')},
    {GetId('i191'), GetId('i192'), GetId('i190'), GetId('i163')},
    {GetId('i167'), GetId('i168'), GetId('i169'), GetId('i172')},
    {GetId('i165'), GetId('i166'), GetId('i170'), GetId('i172')},
    {GetId('i163'), GetId('i164'), GetId('i171'), GetId('i172')},
    {GetId('i104'), GetId('i101'), GetId('i102'), GetId('i103')},
    {GetId('i108'), GetId('i107'), GetId('i106'), GetId('i105')},
    {GetId('i112'), GetId('i111'), GetId('i110'), GetId('i109')},
    {GetId('i114'), GetId('i108'), GetId('i112'), GetId('i113')},
    {GetId('i115'), GetId('i116'), GetId('i117'), GetId('i118')},
    {GetId('i149'), GetId('i150'), GetId('i151'), GetId('i152')},
    {GetId('i158'), GetId('i159'), GetId('i160'), GetId('i160')},
    {GetId('i173'), GetId('i174'), GetId('i175'), GetId('i176')},
    {GetId('i177'), GetId('i178'), GetId('i173'), GetId('i160')},
    {GetId('i179'), GetId('i185'), GetId('i163'), GetId('i122')},
    {GetId('i215'), GetId('i214'), GetId('i213'), GetId('i143')},
    {GetId('i224'), GetId('i225'), GetId('i222'), GetId('i222')},
    {GetId('i226'), GetId('i227'), GetId('i224'), GetId('i213')},
    {GetId('i308'), GetId('i309'), GetId('i191'), GetId('i200')},
    {GetId('i312'), GetId('i315'), GetId('i127'), GetId('i128')},
    {GetId('i232'), GetId('i233'), GetId('i110'), GetId('i176')},
    {GetId('i325'), GetId('i324'), GetId('i202'), GetId('i119')},
    {GetId('i322'), GetId('i323'), GetId('i141'), GetId('i158')},
    {GetId('i272'), GetId('i273'), GetId('i274'), GetId('i152')},
    {GetId('i274'), GetId('i275'), GetId('i108'), GetId('i152')},
    {GetId('i334'), GetId('i335'), GetId('i279'), GetId('i112'), GetId('i108')},
    {GetId('i306'), GetId('i307'), GetId('i144'), GetId('i112'), GetId('i160')}, 
    {GetId('i282'), GetId('i283'), GetId('i204'), GetId('i110'), GetId('i110')},
    {GetId('i316'), GetId('i317'), GetId('i112'), GetId('i114'), GetId('i114')},
    {GetId('i279'), GetId('i280'), GetId('i122'), GetId('i122'), GetId('i122')},
    {GetId('i243'), GetId('i244'), GetId('i240'), GetId('i167'), GetId('i152')},
    {GetId('i245'), GetId('i246'), GetId('i240'), GetId('i165'), GetId('i152')},
    {GetId('i247'), GetId('i248'), GetId('i240'), GetId('i163'), GetId('i152')},
    {GetId('i318'), GetId('i321'), GetId('i279'), GetId('i157'), GetId('i157')},
    {GetId('i228'), GetId('i229'), GetId('i101'), GetId('i167'), GetId('i190')},
    {GetId('i222'), GetId('i223'), GetId('i125'), GetId('i190'), GetId('i101')},
    {GetId('i220'), GetId('i221'), GetId('i218'), GetId('i121'), GetId('i121')},
    {GetId('i202'), GetId('i203'), GetId('i121'), GetId('i157'), GetId('i152')},
    {GetId('i200'), GetId('i201'), GetId('i102'), GetId('i102'), GetId('i190')},
    {GetId('i188'), GetId('i189'), GetId('i176'), GetId('i117'), GetId('i186')},
    {GetId('i161'), GetId('i162'), GetId('i163'), GetId('i129'), GetId('i119')},
    {GetId('i155'), GetId('i156'), GetId('i157'), GetId('i157'), GetId('i149')},
    {GetId('i153'), GetId('i154'), GetId('i152'), GetId('i152'), GetId('i149')},
    {GetId('i145'), GetId('i146'), GetId('i147'), GetId('i148'), GetId('i148')},
    {GetId('i141'), GetId('i142'), GetId('i143'), GetId('i144'), GetId('i144')},
    {GetId('i119'), GetId('i120'), GetId('i121'), GetId('i122'), GetId('i101')},
    {GetId('i123'), GetId('i124'), GetId('i125'), GetId('i125'), GetId('i126')},
    {GetId('i218'), GetId('i219'), GetId('i102'), GetId('i151'), GetId('i148')},
    {GetId('i267'), GetId('i268'), GetId('i176'), GetId('i106'), GetId('i143')},
    {GetId('i270'), GetId('i271'), GetId('i240'), GetId('i152'), GetId('i152')},
    {GetId('i310'), GetId('i311'), GetId('i151'), GetId('i106'), GetId('i110'), GetId('i122')},
    {GetId('i304'), GetId('i305'), GetId('i140'), GetId('i143'), GetId('i140'), GetId('i143')},
    {GetId('i327'), GetId('i328'), GetId('i218'), GetId('i157')},
    {GetId('i276'), GetId('i277'), GetId('i138')},
    {GetId('i337'), GetId('i336'), GetId('i252'), GetId('i250'), GetId('i254')},

    {GetId('i457'), GetId('i456'), GetId('i145'), GetId('i209')},
    {GetId('i459'), GetId('i458'), GetId('i215'), GetId('i215')},
    {GetId('i461'), GetId('i460'), GetId('i217'), GetId('i228')},
    
}
--限定购买妖力结晶数量数组
i284_BuyNum = {}
--限定妖力结晶使用次数
i284_UseNum = {}

--觉醒石购买次数
i288_BuyNum = {}
--阿哈利姆神石购买次数
i297_BuyNum = {}

--不能一起佩戴的东西
local Item_Not_Togerther = {
    {"妖刀", GetId('i131'), GetId('i132'), GetId('i133'), GetId('i134'), GetId('i262'), GetId('i263'), GetId('i350'), GetId('i351'), GetId('i352'), GetId('i353'), GetId('i354'), GetId('i355'), GetId('i356')},
    {"圣剑", GetId('i304')},
    {"群星之怒", GetId('i302')},
    {"斩敌巨斧", GetId('i316')},
    {"灰烬兜帽", GetId('i318'),GetId('i319'),GetId('i320')},
    {"阿哈利姆神杖", GetId('i310')},
    {"闪烁匕首", GetId('i236'), GetId('i234')},
    {"遗物之刃", GetId('i322')},
    {"雪落法杖", GetId('i325')},
    {"魔焰之心", GetId('i330')},
    {"玲珑心", GetId('i327')},
    {"魔龙枪", GetId('i282')},
    {"永恒之物", GetId('i332')},
    {"三元重戟", GetId('i334'), GetId('i453')},
    {"海盗帽", GetId('i340')},
    {"幽冥书", GetId('i341')},
    {"灭世剑", GetId('i342')},
    {"幻术师披风", GetId('i343')},
    {"法术棱镜", GetId('i344')},
    {"智灭", GetId('i345')},
    {"提尔的祝福神像", GetId('i337')},
    {"缚灵锤", GetId('i441')},
    {"海神三叉戟", GetId('i301')},
    {"巨人之戒", GetId('i007'), GetId('i454')},
    {"无锋长剑", GetId('i008'), GetId('i455')},
    {"深渊之剑", GetId('i457')},
    {"碎星弩炮", GetId('i459')},
    {"炎阳纹章", GetId('i461')},
}
--合成的适合需要继承次数的装备   魔焰之心 恐鳌之心 斩敌巨斧 掠夺者之斧 血精石 玲珑心 振魂石 
local Item_Inherit_Charges = {GetId('i330'),GetId('i145'),GetId('i147'),GetId('i220'),GetId('i327'),GetId('i218')}
--合成的装备每一点能量所增加的数值
local Item_Inherit_Number = {
    {"魔焰之心",GetId('i330'),"life",2},
    {"恐鳌之心",GetId('i145'),"life",2},
    {"掠夺者之斧",GetId('i147'),"life",1},
    {"血精石",GetId('i220'),"mana",2},
    {"玲珑心",GetId('i327'),"mana",1},
    {"振魂石",GetId('i218'),"mana",1}
}
--返回 类型 点数 以及每点的值 血3蓝4
function GetCountAndTypeByItemID(itemID)
    local count = 0
    local type = ""
    local value = 3
    for i, v in ipairs(Item_Inherit_Number) do
        if(itemID == v[2]) then
            type = v[3]
            count = v[4]
            if("life" == type) then
                value = 4
            elseif("mana" == type) then
                value = 3
            end
            return type,value,count
        end
    end
    return type,value,count
end

--1级宝箱可能抽到的东西（权重）（一定要从小到大排列）
local BOX_1_Drop = {
    --巨魔战将
    {2, 'i724'},
    --固定天赋书
    {5, 'i731', 'i732', 'i733', 'i734', 'i735', 'i736', 'i737', 'i738', 'i739', 'i740', 'i741', 'i742',  'i744', 'i745', 'i747', 'i748', 'i749', 'i750', 'i751', 'i752'},
    {20, 'i126', 'i133', 'i131', 'i262', 'i140', 'i143', 'i147', 'i152', 'i157','i212','i222','i228'},
    {30, 'i127', 'i104', 'i108', 'i112', 'i160', 'i163', 'i165', 'i167', 'i191','i213'},
    {40, 'i001'}
}
local BOX_2_Drop = {
    --巨魔战将
    {3, 'i724'},
    {5, 'i126', 'i133', 'i131', 'i262', 'i140', 'i143', 'i147', 'i152', 'i157','i283'},
    {8, 'i127', 'i104', 'i108', 'i112', 'i160', 'i163', 'i165', 'i167', 'i191'},
    {10, 'i001'},
    --固定天赋书
    {15, 'i731', 'i732', 'i733', 'i734', 'i735', 'i736', 'i737', 'i738', 'i739', 'i740', 'i741', 'i742',  'i744', 'i745', 'i747', 'i748', 'i749', 'i750', 'i751', 'i752'},
    {35, 'i001','i203','i189','i185','i178','i162','i156','i154','i152','i146','i142','i139','i221','i328'},
    {40, 'i114','i115','i119','i129','i186','i193','i198','i200','i128','i210','i216','i214'},
    {50, 'i002'}
}

local BOX_3_Drop = {
    {5, 'i001','i203','i189','i185','i178','i162','i156','i154','i152','i146','i142','i139','i328'},
    --巨魔战将
    {6, 'i724'},
    {8, 'i114','i115','i119','i129','i186','i193','i198','i200'},
    {10, 'i002','i217'},
    --固定天赋书
    {20, 'i731', 'i732', 'i733', 'i734', 'i735', 'i736', 'i737', 'i738', 'i739', 'i740', 'i741', 'i742',  'i744', 'i745', 'i747', 'i748', 'i749', 'i750', 'i751', 'i752'},
    {40, 'i137','i149','i158','i173','i279','i181','i180','i196'},
    {50, 'i003'}
}
local BOX_4_Drop = {
    {5, 'i137','i149','i158','i173','i279','i181','i180','i196'},
    {8, 'i003'},
    --巨魔战将
    {12, 'i724'},
    --固定天赋书
    {25, 'i731', 'i732', 'i733', 'i734', 'i735', 'i736', 'i737', 'i738', 'i739', 'i740', 'i741', 'i742',  'i744', 'i745', 'i747', 'i748', 'i749', 'i750', 'i751', 'i752'},
    {30, 'i501','i502','i503','i504'},
    {60, 'i123','i132','i134','i138','i141','i145','i153','i155','i161','i177','i184','i188','i202','i209','i220','i217','i215','i005','i327','i263'}
}
--深渊礼包
local Item_Abyss_Open = {
    {20, 'i005'},
    {60, 'i306','i123','i132','i134','i138','i141','i145','i153','i155','i161','i177','i184','i188','i202','i209','i220','i217','i215','i005','i327','i263'}
}
--可以叠加的物品
local Item_Count = {GetId('i127'), GetId('i128'), GetId('i001'), GetId('i002'), GetId('i003'),GetId('i005'),GetId('i235'),GetId('i258'),GetId('i259'),GetId('i260'),GetId('i329'),GetId('y006'),GetId('y008'),GetId('y010'),GetId('y011'),GetId('y012'),GetId("i292"),GetId("i297")}
--可以忽略变强资格的道具
ignore_strong_item = {}
--变强资格商店数组
Rshop_Items = {GetId("c001"),GetId("c002"),GetId("c003"),GetId("c004"),GetId("c005"),GetId("c006"),GetId("c007"),GetId("c008"),GetId("c009"),GetId("c010"),GetId("c011"),GetId("c012"),GetId("c013")}

function RandomSSR()
    return "i".. GetRandomInt(Item_Tower_SSR[1], Item_Tower_SSR[2])
end
function RandomSR()
    return "i".. GetRandomInt(Item_Tower_SR[1], Item_Tower_SR[2])
end
function RandomR()
    return "i".. GetRandomInt(Item_Tower_R[1], Item_Tower_R[2])
end
function RandomN()
    return "i".. GetRandomInt(Item_Tower_N[1], Item_Tower_N[2])
end

local function ItemOpenCard(unit, skillID)
    
    if(skillID == GetId('I001')) then

        local random = GetRandomInt( 1, 100 )
        local itemID = ""
        if(80 > random) then
            itemID = RandomN()
        else
            itemID = RandomR()
        end
        UnitAddItem( unit, CreateItem(GetId(itemID), GetUnitX(unit), GetUnitY(unit)) )
        return
    end
    if(skillID == GetId('I002')) then

        local random = GetRandomInt( 1, 100 )
        local itemID = ""
        if(5 > random) then
            itemID = RandomSR()
        elseif(80 > random) then
            itemID = RandomR()
        else
            itemID = RandomN()
        end
        UnitAddItem( unit, CreateItem(GetId(itemID), GetUnitX(unit), GetUnitY(unit)) )
        return
    end
    if(skillID == GetId('I003')) then

        local random = GetRandomInt( 1, 100 )
        local itemID = ""
        local content = ""
        if(4 > random) then
            itemID = RandomSSR()
            content = "|cffffcc00玩家|r" .. GetPlayerNameStr(GetOwningPlayer(unit)) .. "|cffffcc00时来运转，抽到了|r" .. Get_ItemData_By_ID(GetId(itemID), "Name") .. "|cffffcc00！|r"
            --刀圈夏季本 欧皇肝帝
            Mall_ActivityTask_Update_Summer(GetOwningPlayer(unit),9,1)
        elseif(42 > random) then
            itemID = RandomSR()
        else
            itemID = RandomR()
        end
        if("" ~= content) then
            DisplayTextToAll(content, 5)
        end
        UnitAddItem( unit, CreateItem(GetId(itemID), GetUnitX(unit), GetUnitY(unit)) )
        return
    end
    if(skillID == GetId('I005')) then

        local random = GetRandomInt( 1, 100 )
        local itemID = ""
        local content = ""
        if(7 > random) then
            itemID = GetId(RandomSSR())
            content = "|cffffcc00玩家|r" .. GetPlayerNameStr(GetOwningPlayer(unit)) .. "|cffffcc00时来运转，抽到了|r" .. Get_ItemData_By_ID(itemID, "Name") .. "|cffffcc00！|r"
            --刀圈夏季本 欧皇肝帝
            Mall_ActivityTask_Update_Summer(GetOwningPlayer(unit),9,1)
        else
            itemID = CardWeight_Get_SR_RandomID(GetPlayerId(GetOwningPlayer(unit)))
        end
        if("" ~= content) then
            DisplayTextToAll(content, 5)
        end
        UnitAddItem( unit, CreateItem(itemID, GetUnitX(unit), GetUnitY(unit)) )
        --刀圈夏季本 抽卡狂魔
        Mall_ActivityTask_Update_Summer(GetOwningPlayer(unit),4,1)
        return
    end
end

local Knife_Arr = {
[GetId('i132')] = {"村正-破灭","村正-无我",{GetId('i350'),GetId('i351')}},
[GetId('i134')] = {"竹光-言灵","竹光-万象",{GetId('i352'),GetId('i353')}},
[GetId('i263')] = {"鬼切-心剑","鬼切-羽矢","鬼切-影刺",{GetId('i354'),GetId('i355'),GetId('i356')}},
}

local function Chose_end(Num, itemID, unit)
    if GetId('i132') == itemID or GetId('i134') == itemID or GetId('i263') == itemID and nil ~= unit and nil ~= Num and nil ~= itemID then
        I308_Action(unit, itemID, Knife_Arr[itemID][GetArrRealLen(Knife_Arr[itemID])][Num])
    end
end

local Flag_Arr = {}
local Trig_Arr = {}

local function Not_Chose(Num, itemID, unit, playerID, GifeChooseDislog, Trig_Arr_playerID)
    if 2 == Flag_Arr[playerID] then 
        Flag_Arr[playerID] = nil
        Trig_Arr[playerID] = nil
        return 
    end
    Chose_end(Num, itemID, unit)
    if nil ~= GifeChooseDislog then
        DialogDisplay(Player(playerID), GifeChooseDislog, false)
        DialogClear(GifeChooseDislog)
        DialogDestroy(GifeChooseDislog)
    end
    if nil ~= Trig_Arr_playerID then
        for i,v in pairs(Trig_Arr_playerID) do
            DestroyTrigger(v)
        end
    end
    Flag_Arr[playerID] = nil
    Trig_Arr[playerID] = nil
end

local japi = require "jass.japi"
local function Chose_MaxLv_Knife(itemID, unit)
    local player = GetOwningPlayer(unit)
    local playerID = GetPlayerId(player)
    ----------------------------------------------------
    if nil == Trig_Arr[playerID] then
        Trig_Arr[playerID] = {}
    end
    local GifeChooseDislog = DialogCreate()
    local trig
    DialogSetMessage(GifeChooseDislog, "请选择")
    local num
    for i = 1, GetArrRealLen(Knife_Arr[itemID][GetArrRealLen(Knife_Arr[itemID])]), 1 do  
         trig = CreateTrigger()
         TriggerRegisterDialogButtonEvent(trig, DialogAddButton(GifeChooseDislog, Knife_Arr[itemID][i], 81))
         AddArrAny(Trig_Arr[playerID], trig)
         TriggerAddAction(trig, 
             function( ... )
                Flag_Arr[playerID] = 2
                Chose_end(i, itemID, unit)
                DialogDisplay(player, GifeChooseDislog, false)
                 DialogClear(GifeChooseDislog)
                 DialogDestroy(GifeChooseDislog)
                 DestroyTrigger(trig)
             end
         )
    end
    if nil == Flag_Arr[playerID] then
        Flag_Arr[playerID] = 1
    end
    delayTimeRunFunc(Not_Chose, 10,{1, itemID, unit, playerID, GifeChooseDislog, Trig_Arr[playerID]})
    DialogDisplay(player, GifeChooseDislog, true)
    ----------------------------------------------------
end

--固定神能书给天赋
local Luck_Shenneng_Arr = {
    GetId('I401'), GetId('I402'), GetId('I403'), GetId('I404'), GetId('I405'), GetId('I406'), GetId('I407'),
    GetId('I408'), GetId('I409'), GetId('I410'), GetId('I411'), GetId('I412'), GetId('I413'), GetId('I414'),GetId('I415'),--GetId('I416'),
    GetId('I417'), GetId('I418'), GetId('I419'), GetId('I420'), GetId('I421'), GetId('I422'),
}

function ItemSkillUsed(skillTarLoc )
    local skillID = GetSpellAbilityId()
    local unit = GetTriggerUnit()
    local defUnit = GetSpellTargetUnit()

    local playerID = GetPlayerId(GetOwningPlayer(unit))
    if(skillID == GetId('I001') or skillID == GetId('I002') or skillID == GetId('I003') or skillID == GetId('I005')) then
        local random = GetRandomInt( 1, 100 )
        if(WAbility_W017(unit) > random) then
            ItemOpenCard(unit, skillID)
            DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00幸运机会！|r" )
        end
    end
    ItemOpenCard(unit, skillID)
    if(skillID == GetId('I004')) then
        local random = GetRandomInt( 1, 100 )
        --[[ local itemID = ""
        if(0 > random) then
            itemID = RandomSSR()
        else
            itemID = RandomSR()
        end ]]
        --UnitAddItem( unit, CreateItem(GetId(itemID), GetUnitX(unit), GetUnitY(unit)) )
        UnitAddItem( unit, CreateItem(GetId('i401'), GetUnitX(unit), GetUnitY(unit)) )
        UnitAddItem( unit, CreateItem(GetId('i411'), GetUnitX(unit), GetUnitY(unit)) )
        UnitAddItem( unit, CreateItem(GetId('i411'), GetUnitX(unit), GetUnitY(unit)) )
        if(Is_Match_Mode == 0) then
            ChooseHeroTypeShow(GetOwningPlayer(unit))
        end
        
        if CheckPlayerHasZanZhu(playerID) then
            UnitAddItem( unit, CreateItem(GetId('i412'), GetUnitX(unit), GetUnitY(unit)) )
        end
        return
    --新手礼包
    elseif(skillID == GetId('I006')) then
        local random = GetRandomInt( 1, 100 )
        local itemID
        if(33 > random) then
            itemID = "i131"
        elseif(66 > random) then
            itemID = "i133"
        else
            itemID = "i262"
        end
        UnitAddItem( unit, CreateItem(GetId(itemID), GetUnitX(unit), GetUnitY(unit)) )
        return
    end
    
    if(skillID == GetId('I167')) then
        I167_Acition()
        return
    end
    if(skillID == GetId('I168')) then
        I168_Acition()
        return
    end
    --三本知识之书
    if(skillID == GetId('I226')) then
        I226_Acition()
        return
    end
    if(skillID == GetId('I227')) then
        I227_Acition()
        return
    end
    if(skillID == GetId('I228')) then
        I228_Acition()
        return
    end
    --满级死灵书
    if(skillID == GetId('I207')) then
        I207_Acition()
        return
    end

   --雪落法杖
    if(skillID == GetId('I243')) then
        i325_Action(unit,skillTarLoc)
        return
    end

    --净魂战锤
    if(skillID == GetId('I338')) then
        i452_Action(unit,skillTarLoc)
        return
    end

    --点金手
    if(skillID == GetId('I247')) then
        I247_Action(unit,defUnit)
        return
    end

    --地精家族的护身符
    if(skillID == GetId('I273')) then
        i278_Action(unit)
        return
    end

    --紫苑
    if(skillID == GetId('I219')) then
        i219_Action(unit,defUnit)
        return
    end
    
    --血棘
    if(skillID == GetId('I220')) then
        i219_Action(unit,defUnit)
        return
    end

    --黑皇杖 
    if(skillID == GetId('I234')) then
        I234_Acition(unit)
        return
    end

    --灵魂之戒 
    if(skillID == GetId('I245')) then
        i238_Acition(unit)
        return
    end

    --幻影斧 
    if(skillID == GetId('I266')) then
        i272_Acition(unit)
        return
    end

    --幻影匕首
    if(skillID == GetId('I267')) then
        i274_Acition(unit)
        return
    end
    --冥火诅咒
    if(skillID == GetId('I285')) then
        i281_Action(unit, defUnit)
        return
    end

    --上古封印 
    if(skillID == GetId('I270') and -1 == IsInTable(defUnit, i276_DefUnit) and GetId('ma01') ~= GetUnitTypeId(defUnit)) then
        i276_Action(defUnit)
        return
    end

    --推推棒
    if(skillID == GetId('I211')) then
        if(IsTerrainPathable(GetLocationX(skillTarLoc), GetLocationY(skillTarLoc), PATHING_TYPE_BUILDABILITY) and 2 ~= Game_Mode) then
            DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00请选择可建造地表传送。|r" )
            RemoveItem(HasItem(unit, GetId('i207')))
            UnitAddItem( unit, CreateItem(GetId('i207'), GetUnitX(unit), GetUnitY(unit)) )
        else
            I211_Action(unit, skillTarLoc, skillID)
        end
        return
    end

    --无尽魔石
    if(skillID == GetId('I259')) then
        local tarItem = GetSpellTargetItem()
        if(nil == tarItem) then
            return
        end
        local itemID = GetItemTypeId(tarItem)
        --破损的妖刀村正
        if(GetId('i131') == itemID) then
            i329_Action(unit, tarItem)
        --破损的妖刀竹光
        elseif(GetId('i133') == itemID) then
            i329_Action(unit, tarItem)
        --破损的妖刀鬼切
        elseif(GetId('i262') == itemID) then
            i329_Action(unit, tarItem)
        else
            DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00请选择一把破损的妖刀|r" )
            SetItemCharges(HasItem(unit, GetId('i329')), GetItemCharges(HasItem(unit, GetId('i329'))) + 1)
        end
        return
    end
    --妖力结晶
    if(skillID == GetId('I308')) then
        local tarItem = GetSpellTargetItem()
        --超过使用次数不给进化返还一个玉
        if 1 == i284_UseNum[playerID] then
            DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00您已经进化过一次妖刀了|r" )
            SetItemCharges(HasItem(unit, GetId('i285')), GetItemCharges(HasItem(unit, GetId('i285'))) + 1)
            return
        end

        if(nil == tarItem) then
            DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00试试把妖刀放在地上再选择强化|r" )
            SetItemCharges(HasItem(unit, GetId('i285')), GetItemCharges(HasItem(unit, GetId('i285'))) + 1)
            return
        end
        local itemID = GetItemTypeId(tarItem)
        --完美的妖刀村正                完美的妖刀竹光                  完美的妖刀鬼切
        if GetId('i132') == itemID or GetId('i134') == itemID or GetId('i263') == itemID then
           Chose_MaxLv_Knife(itemID, unit)
           RemoveItem(tarItem)
        else
            DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00请选择一把完美的妖刀|r" )
            SetItemCharges(HasItem(unit, GetId('i285')), GetItemCharges(HasItem(unit, GetId('i285'))) + 1)
        end
        return
    end
    --永恒闪电 鞋子宝石之类的
    local tarItem
    local itemID
    local flage_exit = false
    for k, arr in pairs(Skill_Item_Arr) do
        if(skillID == k) then
            flage_exit = true
            tarItem = GetSpellTargetItem()
            if(nil == tarItem) then
                DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00试试把装备放在地上再选择强化|r" )
                SetItemCharges(HasItem(unit, skillID), GetItemCharges(HasItem(unit, skillID)) + 1)
                return
            end
            itemID = GetItemTypeId(tarItem)
            Up_item_level(itemID, skillID, unit, tarItem)
            return
        end
    end
    if flage_exit then
        return
    end

    --飞鞋返还CD逻辑
    if(skillID == GetId('I233') or skillID == GetId('I324') or skillID == GetId('I325') or skillID == GetId('I326') ) then
        if(IsTerrainPathable(GetLocationX(skillTarLoc), GetLocationY(skillTarLoc), PATHING_TYPE_BUILDABILITY) and 2 ~= Game_Mode) then
    --[[         DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00请选择可建造地表传送。|r" )
            RemoveItem(HasItem(unit, GetId('i230')))
            UnitAddItem( unit, CreateItem(GetId('i230'), GetUnitX(unit), GetUnitY(unit)) ) ]]
        else
            I211_Action(unit, skillTarLoc, skillID)
        end
        return
    end
    --古尔丹之颅
    if(skillID == GetId('I246')) then
        --DisplayTextToForce(GetPlayersAll(), "古尔丹之颅")
        i246_Acition(unit)
        return
    end
    --神能之书
    if(skillID == GetId('I253')) then
        --DisplayTextToForce(GetPlayersAll(), "神能之书")
        i258_SkillRandom(unit,defUnit)
        return
    end
    --定向的神能书
    if -1 ~= IsInTable(skillID, Luck_Shenneng_Arr) then
        i258_LuckShop_Book(unit,defUnit, skillID)
        return
    end
    if(skillID == GetId('I440')) then
        I440_Acition(unit,defUnit)
        return
    end
    --神能结晶
    if(skillID == GetId('I254')) then
        --DisplayTextToForce(GetPlayersAll(), "神能结晶")
        i258_StarUp(unit,defUnit)
        return
    end

    --神能宝石
    if(skillID == GetId('I260')) then
        i264_StarUp(unit,defUnit)
        return
    end

    --神书之羽
    if(skillID == GetId('I255')) then
        --DisplayTextToForce(GetPlayersAll(), "神书之羽")
        i258_StarRandom(unit,defUnit)
        return
    end

    --升星石
    if(skillID == GetId('I345')) then
        i258_Star10(unit,defUnit)
        return
    end

    --觉醒石
    if(skillID == GetId('I347')) then
        i288_JueXing(unit, defUnit)
        return
    end

    --阿哈利姆神石
    if skillID == GetId("I352") then
        i297_AghanimStone(unit, defUnit)
        return
    end

    --挑战装备自选宝箱
    if skillID == GetId("I354") then
        i298_OpenChallengeItemPanel(unit)
        return
    end

    --自选妖刀礼包
    if(skillID == GetId('I346')) then
        SelectItemYaoDao(GetOwningPlayer(unit))
        return
    end

    --第二把刀
    if(skillID == GetId('I355')) then
        local player = GetOwningPlayer(unit)
        if 19 > cur_monLv then
            local playerIndex = GetPlayerId(player) + 1
			DisplayTextToPlayer(player, 0, 0, "|cffcd000019回合后才可打开。|r")
            local unit = Player_Build_Box[playerIndex]
            local itemNew = CreateItem(GetId("i299"), GetUnitX(unit), GetUnitY(unit))
            UnitAddItem(unit, itemNew)
			AddArrAny(ItemLock_ALL[playerIndex], itemNew)
            return
        end
        SelectItemYaoDao_2(player)
        return
    end

    --幽冥书
    if(skillID == GetId('I292')) then
        i292_Acition(unit)
        return
    end
    --幻术师披风 
    if(skillID == GetId('I295')) then
        i295_Acition(unit)
        return
    end

    --削弱卡
    if(skillID == GetId('I011')) then
        I011_Action(unit)
        return
    end
    --陷害卡
    if(skillID == GetId('I012')) then
        I012_Action(unit,defUnit)
        return
    end
    --偷窃卡
    if(skillID == GetId('I013')) then
        I013_Action(unit,defUnit)
        return
    end
    --浩劫卡
    if(skillID == GetId('I014')) then
        I014_Action(unit)
        return
    end
    --枯萎卡
    if(skillID == GetId('I015')) then
        I015_Action(unit)
        return
    end
    --护盾卡
    if(skillID == GetId('I016')) then
        I016_Action(unit)
        return
    end
    --奋战卡
    if(skillID == GetId('I017')) then
        I017_Action(unit)
        return
    end
    --赦令卡
    if(skillID == GetId('I018')) then
        I018_Action(unit)
        return
    end
    --铠甲卡
    if(skillID == GetId('I019')) then
        I019_Action(unit)
        return
    end
    --加速卡
    if(skillID == GetId('I020')) then
        I020_Action(unit)
        return
    end
    --毁灭卡
    if(skillID == GetId('I021')) then
        I021_Action(unit)
        return
    end
    --灭法卡
    if(skillID == GetId('I022')) then
        I022_Action(unit,defUnit)
        return
    end
    --军械卡
    if(skillID == GetId('I023')) then
        I023_Action(unit)
        return
    end
    --避祸卡
    if(skillID == GetId('I024')) then
        I024_Action(unit)
        return
    end
    --补货卡
    if(skillID == GetId('I025')) then
        I025_Action(unit)
        return
    end
    --破产卡
    if(skillID == GetId('I026')) then
        I026_Action(unit,defUnit)
        return
    end
    --灯笼
    if(skillID == GetId('I027')) then
        y012_Action(unit,defUnit)
        return
    end
end

function GetIndexByItemInUnit(unit, item)
    local itemSolt
    local soltIndex = 0
    while(6 > soltIndex) do
        itemSolt = UnitItemInSlot(unit, soltIndex)
        if(itemSolt == item) then
            return soltIndex
        end
        soltIndex = soltIndex + 1
    end
    return -1
end

function HasItem(unit, itemID )
    local soltIndex = 0
    local item
    while(6 > soltIndex) do
        item = UnitItemInSlot(unit, soltIndex)
        if(itemID == GetItemTypeId(item) and item ~= GetManipulatedItem()) then
            return item
        end
        soltIndex = soltIndex + 1
    end
    return nil
end

local function HasItemAtIndex(unit, itemIDList)
    local indexArr = {}
    local soltIndex = 0
    local hasAll = true
    for i, v in pairs(itemIDList) do
        if(1 < i) then
            hasAll = false
            soltIndex = 0
            while(6 > soltIndex) do
                if(v == GetItemTypeId(UnitItemInSlot(unit, soltIndex)) and -1 == IsInTable(soltIndex, indexArr)) then
                    indexArr[#indexArr + 1] = soltIndex
                    hasAll = true
                    break
                end
                soltIndex = soltIndex + 1
            end
            if(false == hasAll) then
                break
            end
        end
    end
    if(false == hasAll) then
        indexArr = {}
    end
    return indexArr
end

function Get_Hero_Arr(player)
    local Arr = {}
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 10000, null)
    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, unit)
        if IsUnitOwnedByPlayer(unit, player) and IsUnitType(unit, UNIT_TYPE_HERO) then 
            AddArrAny(Arr, unit)
        end
        if (nil == unit) then break end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    return Arr
end

function Item_Get()
    local getItemID = GetItemTypeId(GetManipulatedItem()) 
    local unit = GetManipulatingUnit()
--[[     --金币福袋
    if(GetId('i421') == getItemID) then
        Abyss_gold_bless_use()
        return
    end ]]
    --地上金币加钱
    local player = GetOwningPlayer(unit)
    local Loc = GetUnitLoc(unit)


    if(GetId('i031') == getItemID) then
        local gold =  GetRandomInt(200, 400) 
        local num = cur_monLv * 0.05
        gold = math.ceil(gold * num)
        DisplayTextToPlayer(player, 0, 0, "您获得了意外之财，奖励|cffffcc00金币："..gold.."|r")
        CreateEffAtLoc("Abilities\\Spells\\Other\\Transmute\\PileofGold.mdl", Loc, 1, 1)
        SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + gold)
        return
    end

    if(GetId('i032') == getItemID) then
        local num = GetRandomInt(400, 1000) 
        for i,Unit in pairs(Get_Hero_Arr(player)) do
            if IsUnitIllusion(Unit) or 30 == GetUnitLevel(Unit) then
                return
            end
            AddHeroXP(Unit, num, true)
            CreateEffByUnit("Abilities\\Spells\\Other\\Levelup\\LevelupCaster.mdl", Unit, "origin", 1.0)
        end
        DisplayTextToPlayer(player, 0, 0, "您的所有英雄获得："..num.."点经验")
        return
    end
    if GetId('i033') == getItemID or GetId('i036') == getItemID then
        local num = GetRandomInt(1, 3) 
        if GetId('i036') == getItemID then
            num = GetRandomInt(3, 5) 
        end
        for i,Unit in pairs(Get_Hero_Arr(player)) do
            SetHeroStr( Unit, GetHeroStr(Unit, false) + num, false )
            CreateTextTagByUnit("|cFFF00000力量+"..num.."|r", 0.03, Unit)
        end
        DisplayTextToPlayer(player, 0, 0, "您的所有英雄获得|cffffcc00"..num.."点|r|cFFF00000力量|r")
        return
    end
    if GetId('i034') == getItemID or GetId('i037') == getItemID then
        local num = GetRandomInt(1, 3) 
        if GetId('i037') == getItemID then
            num = GetRandomInt(3, 5) 
        end
        for i,Unit in pairs(Get_Hero_Arr(player)) do
            SetHeroAgi( Unit, GetHeroAgi(Unit, false) + num, false )
            CreateTextTagByUnit("|cff66CD00敏捷+"..num.."|r", 0.03, Unit)
        end
        DisplayTextToPlayer(player, 0, 0, "您的所有英雄获得|cffffcc00"..num.."|r|cff66CD00点敏捷|r")
        return
    end
    if GetId('i035') == getItemID or GetId('i038') == getItemID then
        local num = GetRandomInt(1, 3) 
        if GetId('i038') == getItemID then
            num = GetRandomInt(3, 5) 
        end
        for i,Unit in pairs(Get_Hero_Arr(player)) do
            SetHeroInt( Unit, GetHeroInt(Unit, false) + num, false )
            CreateTextTagByUnit("|cff5CACEE智力+"..num.."|r", 0.03, Unit)
        end
        DisplayTextToPlayer(player, 0, 0, "您的所有英雄获得|cffffcc00"..num.."点|r|cff5CACEE智力|r")
        return
    end

    --皮肤碎片
    if(GetId('i422') == getItemID) then
        DisplayTextToAll("|cffffcc00皮肤碎片被捡起，所有玩家皮肤碎片+1。输入-jf查看皮肤碎片。|r", 3)
        for i = 0, 3, 1 do
            DZAPI_Update_Skin_Piece(Player(i), 1)
        end
        return
    end
    --只能工人携带的物品
    if(false == IsBOX(unit) and false == IsWorker(unit)) then
        if 10 < GetItemLevel(GetManipulatedItem()) then
            DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00只有工人才能携带|r")
            UnitRemoveItemSwapped( GetManipulatedItem(), unit)
            return
        end
        --必须要能量圈才能携带的物品
        if(GetId('i131') == getItemID or GetId('i133') == getItemID or GetId('i262') == getItemID) then
            DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00‘破损的妖刀’只有存入|r|cff66CD00能量圈|r|cffffcc00才能吸取魂魄|r")
            UnitRemoveItemSwapped( GetManipulatedItem(), unit)
            return
        end
    end

    --能量圈无法携带的物品
    if(IsBOX(unit) and (GetId('i256') == getItemID or GetId('i278') == getItemID))then
        DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00能量圈无法携带此道具|r")
        UnitRemoveItemSwapped( GetManipulatedItem(), unit)
        return
    end

    local tarCount = 0
    --加血或者加蓝的物品捡起来或者得到时添加属性
    if(false == IsBOX(unit) and false == IsWorker(unit) and -1 ~= IsInTable(getItemID, Item_Inherit_Charges))then
        tarCount = GetItemCharges(GetManipulatedItem())
        if(tarCount > 0) then
            local type = ""
            local value = 0
            type,value = GetCountAndTypeByItemID(getItemID)
            if("life" == type) then 
                SetUnitState( unit, UNIT_STATE_MAX_LIFE, GetUnitState(unit, UNIT_STATE_MAX_LIFE) + value * tarCount)
            elseif("mana" == type) then
                SetUnitState( unit, UNIT_STATE_MAX_MANA, GetUnitState(unit, UNIT_STATE_MAX_MANA) + value * tarCount)
            end
        end
    end

    --设置物品无敌
    if(false == IsItemInvulnerable(GetManipulatedItem()))then
        SetItemInvulnerable( GetManipulatedItem(), true )
    end

    --检测是否绑定
    if(false == AnyUnitPickUp(unit, GetManipulatedItem())) then
        UnitRemoveItemSwapped( GetManipulatedItem(), unit)
        return
    end
--[[     --检测是否有资格
    if(false == IsBOX(unit) and false == IsWorker(unit) and 10 < GetItemLevel(GetManipulatedItem())) then
        DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00只有工人才能携带|r")
        UnitRemoveItemSwapped( GetManipulatedItem(), unit)
        return
    end ]]
    if(2 ~= Game_Mode and false == IsBOX(unit) and false == IsWorker(unit) and 3 < GetItemLevel(GetManipulatedItem()) and -1 == IsInTable(GetManipulatedItem(), ignore_strong_item)) then
        if(IsXiongLingHuoBan(unit) and getItemID ~= GetId(A_ITEM_ID)) then
            if(0 >= GetUnitAbilityLevel(Tower_ALL[GetUnitUserData(unit)], GetId('B015'))) then
                DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00该单位还没有资格佩戴这个等级的装备|r")
                UnitRemoveItemSwapped( GetManipulatedItem(), unit)
                return
            end
        else
            if(0 >= GetUnitAbilityLevel(unit, GetId('B015'))) then
                DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00该单位还没有资格佩戴这个等级的装备|r")
                --圣剑
                if(getItemID == GetId('i304'))then
                    SetUnitState( unit, ConvertUnitState(0x25), GetUnitState(unit, ConvertUnitState(0x25)) - 0.2 )
                    --DisplayTextToForce(GetPlayersAll(), "攻击间隔减少后".. GetUnitState(unit, ConvertUnitState(0x25)))
                end
                if getItemID == GetId('i282') then
                    if(false == IsUnitType(unit, UNIT_TYPE_MELEE_ATTACKER)) then
                        SetUnitState( unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) + 200 )
                        if 3 ~= GAME_ENDLESS_TYPE then
                            SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) + 200)
                        end
                    else
                        SetUnitState( unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) + 100 )
                        if 3 ~= GAME_ENDLESS_TYPE then
                            SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) + 100)
                        end
                    end
                end
                UnitRemoveItemSwapped( GetManipulatedItem(), unit)
                return
            end
        end
    end

    --合成
    local deleIndexArr = {}
    local itemU
    local itemID = nil
    for i, list in pairs(itemComList) do
        if(-1 ~= IsInTable(getItemID, list)) then
            deleIndexArr = HasItemAtIndex(unit, list)
            if(0 < #deleIndexArr) then
                for u, y in pairs(deleIndexArr) do
                    itemU = UnitItemInSlot(unit, y) 
                    itemID = GetItemTypeId(itemU)
                    if(GetItemCharges(itemU) > 0 and -1 ~= IsInTable(itemID, Item_Inherit_Charges)) then
                        tarCount = GetItemCharges(itemU)
                        RemoveItem(itemU)
                    elseif(GetItemCharges(itemU) > 1) then
                        SetItemCharges(itemU, GetItemCharges(itemU) - 1)
                    else
                        RemoveItem(itemU)
                    end 
                end
                itemU = CreateItem(list[1], GetUnitX(unit), GetUnitY(unit))
                itemID = GetItemTypeId(itemU)
                if(tarCount > 0 and -1 ~= IsInTable(itemID, Item_Inherit_Charges)) then
                    SetItemCharges(itemU, tarCount) 
                end
                UnitAddItem( unit, itemU )
                CreateEffByUnit("Abilities\\Spells\\Items\\AIlm\\AIlmTarget.mdl", unit, "origin", 1.0)
                return
            end
        end
    end

    local itemSolt
    local redItemNum = 0
    for i = 0, 5, 1 do
        itemSolt = UnitItemInSlot(unit, i)
        if 5 == GetItemLevel(itemSolt) then
            redItemNum = redItemNum + 1
        end
        if redItemNum > 4 then
            DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00每个英雄最多携带4件神器级别的装备|r")
            UnitRemoveItemSwapped( GetManipulatedItem(), unit)
            return
        end 
    end

    deleIndexArr = {}
    --检查是否有同类物品
    if(false == IsWorker(unit) and false == IsBOX(unit)) then
        local flag = ""
        for i, list in pairs(Item_Not_Togerther) do
            if(-1 ~= IsInTable(getItemID, list) and 1 ~= IsInTable(getItemID, list)) then
                for u = 2, #list, 1 do
                    if(nil ~= HasItem(unit, list[u])) then
                        flag = list[1]
                        break
                    end
                end
                if("" ~= flag) then
                    DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00该单位已经拥有了‘".. flag .."’种类的装备|r")
                    UnitRemoveItemSwapped( GetManipulatedItem(), unit)
                    return
                end
            end
        end
    end

    --叠加物品
    if(-1 ~= IsInTable(getItemID, Item_Count)) then
        local itemU = HasItem(unit, getItemID)
        if(nil ~= itemU) then
            SetItemCharges(itemU, GetItemCharges(itemU) + GetItemCharges(GetManipulatedItem()))
            RemoveItem(GetManipulatedItem())
            return
        end
    end

    --圣剑
    if(false == IsBOX(unit) and false == IsWorker(unit) and getItemID == GetId('i304'))then
        SetUnitState( unit, ConvertUnitState(0x25), GetUnitState(unit, ConvertUnitState(0x25)) - 0.2 )
        --DisplayTextToForce(GetPlayersAll(), "攻击间隔".. GetUnitState(unit, ConvertUnitState(0x25)))	
        return
    end

    --海神三叉戟
    if(false == IsBOX(unit) and false == IsWorker(unit) and getItemID == GetId('i301'))then
        if(
            GetId("H002") == GetUnitTypeId(unit) or
            GetId("G035") == GetUnitTypeId(unit) or
            GetId("G043") == GetUnitTypeId(unit) or
            GetId("H009") == GetUnitTypeId(unit) or
            GetId("G044") == GetUnitTypeId(unit) or
            GetId("G097") == GetUnitTypeId(unit) or
            GetId("H011") == GetUnitTypeId(unit) or
            GetId("G051") == GetUnitTypeId(unit) or
            GetId("G063") == GetUnitTypeId(unit) or
            GetId("H057") == GetUnitTypeId(unit) or
            GetId("G099") == GetUnitTypeId(unit)
        )then 
            local unitID = GetUnitTypeId(unit)
            local attribute = Get_UnitData_By_ID(unitID, "Primary")
            if "STR" == attribute then
                UnitAddAbility( unit, GetId("T541") )
                UnitMakeAbilityPermanent( unit, true, GetId("T541") )
            elseif "AGI" == attribute then
                UnitAddAbility( unit, GetId("T542") )
                UnitMakeAbilityPermanent( unit, true, GetId("T542") )
            elseif "INT" == attribute then
                UnitAddAbility( unit, GetId("T543") )
                UnitMakeAbilityPermanent( unit, true, GetId("T543") )
            end
        end
        return
    end

    --巨人之戒
    if(false == IsBOX(unit) and false == IsWorker(unit) and getItemID == GetId('i007'))then
            local unitID = GetUnitTypeId(unit)
            local attribute = Get_UnitData_By_ID(unitID, "Primary")
            if "STR" == attribute then
                UnitAddAbility( unit, GetId("I340") )
                UnitMakeAbilityPermanent( unit, true, GetId("I340") )
            elseif "AGI" == attribute then
                UnitAddAbility( unit, GetId("I341") )
                UnitMakeAbilityPermanent( unit, true, GetId("I341") )
            elseif "INT" == attribute then
                UnitAddAbility( unit, GetId("I342") )
                UnitMakeAbilityPermanent( unit, true, GetId("I342") )
            end
            local size = Get_UnitData_By_ID(unitID, "modelScale") * 1.6
            SetUnitScale(unit, size, size, size )
            i007_Action(unit)
        return
    end
    --深渊之剑
    if(false == IsBOX(unit) and false == IsWorker(unit) and getItemID == GetId('i457'))then
            local unitID = GetUnitTypeId(unit)
            local attribute = Get_UnitData_By_ID(unitID, "Primary")
            if "STR" == attribute then
                UnitAddAbility( unit, GetId("I444") )
                UnitMakeAbilityPermanent( unit, true, GetId("I444") )
            elseif "AGI" == attribute then
                UnitAddAbility( unit, GetId("I445") )
                UnitMakeAbilityPermanent( unit, true, GetId("I445") )
            elseif "INT" == attribute then
                UnitAddAbility( unit, GetId("I446") )
                UnitMakeAbilityPermanent( unit, true, GetId("I446") )
            end
        return
    end

    --碎星弩炮 这里要小心类似于巨魔和TB这种能切换攻击形态的英雄  --前面的人写的备注也妹处理啊，应该没问题
    if(false == IsBOX(unit) and false == IsWorker(unit) and getItemID == GetId('i459')) then
        local unitID = GetUnitTypeId(unit)
        local attribute = Get_UnitData_By_ID(unitID, "Primary")
        --近战
        if(IsUnitType(unit, UNIT_TYPE_MELEE_ATTACKER)) then
            UnitAddAbility( unit, GetId("I447") )
            UnitMakeAbilityPermanent( unit, true, GetId("I447") )
            if "STR" == attribute then
                UnitAddAbility( unit, GetId("I449") )
                UnitMakeAbilityPermanent( unit, true, GetId("I449") )
            elseif "AGI" == attribute then
                UnitAddAbility( unit, GetId("I450") )
                UnitMakeAbilityPermanent( unit, true, GetId("I450") )
            elseif "INT" == attribute then
                UnitAddAbility( unit, GetId("I451") )
                UnitMakeAbilityPermanent( unit, true, GetId("I451") )
            end
        else
            UnitAddAbility( unit, GetId("I448") )
            UnitMakeAbilityPermanent( unit, true, GetId("I448") )
            if "STR" == attribute then
                UnitAddAbility( unit, GetId("I452") )
                UnitMakeAbilityPermanent( unit, true, GetId("I452") )
            elseif "AGI" == attribute then
                UnitAddAbility( unit, GetId("I453") )
                UnitMakeAbilityPermanent( unit, true, GetId("I453") )
            elseif "INT" == attribute then
                UnitAddAbility( unit, GetId("I454") )
                UnitMakeAbilityPermanent( unit, true, GetId("I454") )
            end
        end
        return
    end
    
    --无锋长剑 近战有效果
    if(false == IsBOX(unit) and false == IsWorker(unit) and getItemID == GetId('i008') and IsUnitType(unit, UNIT_TYPE_MELEE_ATTACKER) ) then
            SetUnitState( unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) + 200 )
            if 3 ~= GAME_ENDLESS_TYPE then
                SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) + 200)
            end
        return
    end

    --魔龙枪 近战减半
    if(false == IsBOX(unit) and false == IsWorker(unit) and getItemID == GetId('i282')) then
        if(false == IsUnitType(unit, UNIT_TYPE_MELEE_ATTACKER)) then
            SetUnitState( unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) + 200 )
            if 3 ~= GAME_ENDLESS_TYPE then
                SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) + 200)
            end
        else
            SetUnitState( unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) + 100 )
            if 3 ~= GAME_ENDLESS_TYPE then
                SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) + 100)
            end
        end
        return
    end

    --装备是神杖
    if(false == IsBOX(unit) and false == IsWorker(unit)) then
        --魔焰之心
        if(GetId('i330') == getItemID) then
            i330_Action(unit)
            return
        end
        --永恒之物
        if(GetId('i332') == getItemID) then
            i332_Action(unit)
            return
        end
        if getItemID == GetId(A_ITEM_ID) then
            Use_A_Item(unit)
            return
        end
    end


    local useItem = GetManipulatedItem()
    --神符
    if (GetItemTypeId(useItem) == GetId('i718')) then
        i718_723_Action01(unit,useItem)
    elseif (GetItemTypeId(useItem) == GetId('i719')) then
        i718_723_Action02(unit,useItem)
    elseif (GetItemTypeId(useItem) == GetId('i720')) then
        i718_723_Action03(unit,useItem)
    elseif (GetItemTypeId(useItem) == GetId('i721')) then
        i718_723_Action04(unit,useItem)
    elseif (GetItemTypeId(useItem) == GetId('i722')) then
        i718_723_Action05(unit,useItem)
    elseif (GetItemTypeId(useItem) == GetId('i723')) then
        i718_723_Action06(unit,useItem)
    end
end

function ItemDamageActionBefore(realAtker, attacker, defUnit)
    --幻象处理
    if(IsUnitIllusion(attacker))
    then
        return
    end
    --狂战斧
    if((nil ~= HasItem(attacker, GetId('i115')) or nil ~= HasItem(attacker, GetId('i209')) or nil ~= HasItem(attacker, GetId('i452'))  or nil ~= HasItem(attacker, GetId('i457'))) and 0 ~= japi.EXGetEventDamageData(2) and IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER)) then
        i115_Action()
    end
    --遗物之刃
    if(nil ~= HasItem(attacker, GetId('i322')) and 0 ~= japi.EXGetEventDamageData(2) and IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER)) then
        i322_Action()
    end
    --遗物之刃伤害  IsUnitIllusion(killUnit)
    if(nil ~= attacker and GetUnitTypeId(attacker) == GetId('q018'))
    then
        i322_Damage(attacker, defUnit)
    end

    --净魂战锤伤害
    if(nil ~= realAtker and GetUnitTypeId(attacker) == GetId('q146'))
    then
        japi.EXSetEventDamage(0)
        i452_Damage(realAtker, defUnit)
    end
end

function ItemDamageActionAfter()
    local attacker = GetEventDamageSource()
    local realAtker = attacker
    local defUnit = GetTriggerUnit()
    
    if( IsTemp(realAtker)) then
        realAtker = Tower_ALL[GetUnitUserData(realAtker)]
    end
    if(nil == realAtker or 0 == japi.GetEventDamage(0)) then
        return
    end
    --幻象处理不继承装备效果
    if(IsUnitIllusion(attacker))
    then
        return
    end
    
    local item = nil
    --EUL的神圣法杖
    if((nil ~= HasItem(realAtker, GetId('i119')) or nil ~= HasItem(realAtker, GetId('i161'))) and isMagicDamage(japi.EXGetEventDamageData(4))) then
        --DisplayTextToAll("法术", 1)
        i119_Action(realAtker)
    end
    --达贡之神力
    if((nil ~= HasItem(realAtker, GetId('i184')) 
        or nil ~= HasItem(realAtker, GetId('i183'))
        or nil ~= HasItem(realAtker, GetId('i182'))
        or nil ~= HasItem(realAtker, GetId('i181'))
        or nil ~= HasItem(realAtker, GetId('i180'))
        or nil ~= HasItem(realAtker, GetId('i179'))) 
        and isMagicDamage(japi.EXGetEventDamageData(4))) then
        i184_Action(realAtker)
    end
    --纷争面纱
    item = HasItem(realAtker, GetId('i200'))
    if(nil ~= item and isMagicDamage(japi.EXGetEventDamageData(4))) then
        japi.EXSetEventDamage(japi.GetEventDamage(0) * 1.1)
    end
    
    if(isMagicDamage(japi.EXGetEventDamageData(4))) then
        --邪念法杖
        if(nil ~= HasItem(realAtker, GetId('i265'))) then
            japi.EXSetEventDamage(japi.GetEventDamage(0) * 1.3)
        --怨念魔杖
        elseif(nil ~= HasItem(realAtker, GetId('i308'))) then
            japi.EXSetEventDamage(japi.GetEventDamage(0) * 1.2)
        end
    end
    --刺客之刃
    item = HasItem(realAtker, GetId('i267'))
    if(nil ~= item and 0 ~= japi.EXGetEventDamageData(2)) then
        i267_Action()
    end

    --完美的妖刀村正
    item = HasItem(realAtker, GetId('i132'))
    if(nil ~= item and isPhyDamage(japi.EXGetEventDamageData(4))) then
        i132_Action()
    end
    --破灭
    item = HasItem(realAtker, GetId('i350'))
    if(nil ~= item) then
        if isPhyDamage(japi.EXGetEventDamageData(4)) then
            CunZheng_Action()
        end
        i350_Action(defUnit)
    end
    --无我
    item = HasItem(realAtker, GetId('i351'))
    if(nil ~= item and isPhyDamage(japi.EXGetEventDamageData(4))) then
        CunZheng_Action()
    end
    item = HasItem(attacker, GetId('i351'))
    if nil ~= item and 0 ~= japi.EXGetEventDamageData(2) then
        i351_Action(attacker, defUnit)
    end

    --完美的妖刀竹光
    item = HasItem(realAtker, GetId('i134'))
    if(nil ~= item and isMagicDamage(japi.EXGetEventDamageData(4))) then
        i134_Action()
    end
    --妖刀竹光进化
    --言灵
    item = HasItem(realAtker, GetId('i352'))
    if(nil ~= item and isMagicDamage(japi.EXGetEventDamageData(4))) then
        ZhuGuang_Action()
    end
    --万象
    item = HasItem(realAtker, GetId('i353'))
    if nil ~= item then
        if isMagicDamage(japi.EXGetEventDamageData(4)) then
            ZhuGuang_Action()
        end
        i353_WX_Eff(realAtker,item)
    end

    --完美的妖刀鬼切
    item = HasItem(realAtker, GetId('i263'))  
    if nil ~= item then
        if(isRealDamage(japi.EXGetEventDamageData(4))) then
            i263_Action2(defUnit)
        else
            i263_Action1(realAtker, defUnit)
        end
    end
    --鬼切妖刀进化普通
    item = HasItem(realAtker, GetId('i354')) or HasItem(realAtker, GetId('i355')) or HasItem(realAtker, GetId('i356'))
    if nil ~= item then
        if isRealDamage(japi.EXGetEventDamageData(4)) then
            GuiQie_Action2(defUnit)
        else
            GuiQie_Action1(realAtker, defUnit)
        end
    end
    --鬼切妖刀进化特殊
    if 0 ~= japi.EXGetEventDamageData(2) then
        if nil ~= HasItem(attacker, GetId('i354')) then
           i354_Atk(attacker, defUnit)
        elseif nil ~= HasItem(attacker, GetId('i355')) then
           i355_Action(attacker)        
        elseif nil ~= HasItem(realAtker, GetId('i356')) then
            i356_ATK(realAtker, defUnit, item)        
        end
    end
    --深渊之剑
    item = HasItem(attacker, GetId('i457'))  
    if nil ~= item and 0 ~= japi.EXGetEventDamageData(2) and IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER) then
        local damage_i457 = japi.GetEventDamage(0)
      --  print_test("damage_i457"..damage_i457, 4)
        damage_i457 = damage_i457 * 1.2
        japi.EXSetEventDamage(damage_i457)
    --    print_test("加成后"..japi.GetEventDamage(0), 4)
    end
end
--单位死亡触发
function ItemUnitDeadAction(killUnit)
    if(nil == killUnit) then
        return
    end
    local deathUnit = GetDyingUnit()
    local playerID = GetPlayerId(GetOwningPlayer(killUnit))
    local item = nil
    local itemID = nil

    local box = Player_Build_Box[playerID + 1]
    local breakFlag = false
    --破损的妖刀
    for i = 0, 5, 1 do
        item = UnitItemInSlot(box, i)
        if(nil ~= item) then
            itemID = GetItemTypeId(item)
            --破损的妖刀村正
            if(GetId('i131') == itemID) then
                i131_Action2(box, deathUnit, item)
                breakFlag = true
            --破损的妖刀竹光
            elseif(GetId('i133') == itemID) then
                i133_Action2(box, deathUnit, item)
                breakFlag = true
            --破损的妖刀鬼切
            elseif(GetId('i262') == itemID) then
                i262_Action2(box, deathUnit, item)
                breakFlag = true
            end
            if(breakFlag) then
                break
            end
        end
    end
    if UnitIsHero(deathUnit) then
        breakFlag = false
        local defunit_playerID
        if 0 < GetUnitAbilityLevel(deathUnit, GetId('N740')) or 0 < GetUnitAbilityLevel(deathUnit, GetId('N701')) then
            defunit_playerID = 1
        elseif 0 < GetUnitAbilityLevel(deathUnit, GetId('N741')) or 0 < GetUnitAbilityLevel(deathUnit, GetId('N702')) then
            defunit_playerID = 2
        elseif 0 < GetUnitAbilityLevel(deathUnit, GetId('N742')) or 0 < GetUnitAbilityLevel(deathUnit, GetId('N703')) then
            defunit_playerID = 3
        elseif 0 < GetUnitAbilityLevel(deathUnit, GetId('N743')) or 0 < GetUnitAbilityLevel(deathUnit, GetId('N704')) then
            defunit_playerID = 4
        end
        local box_defunit = box
        if nil ~= defunit_playerID then
            box_defunit = Player_Build_Box[defunit_playerID]
        end

        for i = 0, 5, 1 do
            item = UnitItemInSlot(box_defunit, i)
            if(nil ~= item) then
                itemID = GetItemTypeId(item)
                --妖力结晶
                if GetId('i284') == itemID then
                    i284_Action(box_defunit, deathUnit, item)
                    breakFlag = true
                end
                if(breakFlag) then
                    break
                end
            end
        end
    end
    
    local tarCount
    local count = 0
    local lifeNum
    local type
    local value
    
    --魔焰之心or恐鳌之心or掠夺者之斧 
    if(nil ~= HasItem(killUnit, GetId('i330')) and GetItemCharges(HasItem(killUnit, GetId('i330'))) < 10000) then
        item = HasItem(killUnit, GetId('i330'))
    elseif(nil ~= HasItem(killUnit, GetId('i145')) and GetItemCharges(HasItem(killUnit, GetId('i145'))) < 5000) then
        item = HasItem(killUnit, GetId('i145'))
    elseif(nil ~= HasItem(killUnit, GetId('i147')) and GetItemCharges(HasItem(killUnit, GetId('i147'))) < 1500) then
        item = HasItem(killUnit, GetId('i147'))
    end
    if(GetItemTypeId(item) == GetId('i330') or GetItemTypeId(item) == GetId('i145') or GetItemTypeId(item) == GetId('i147'))then
        itemID = GetItemTypeId(item)
        type,value,count = GetCountAndTypeByItemID(itemID)
        tarCount = GetItemCharges(item)
        tarCount = tarCount + count
        SetItemCharges(item, tarCount) 
        lifeNum = GetUnitState(killUnit, UNIT_STATE_MAX_LIFE) + count * value
        SetUnitState( killUnit, UNIT_STATE_MAX_LIFE, lifeNum)
    end
    --血精石or玲珑心or振魂石
    if(nil ~= HasItem(killUnit, GetId('i220')) and GetItemCharges(HasItem(killUnit, GetId('i220'))) < 10000) then
        item = HasItem(killUnit, GetId('i220'))
    elseif(nil ~= HasItem(killUnit, GetId('i327')) and GetItemCharges(HasItem(killUnit, GetId('i327'))) < 5000) then
        item = HasItem(killUnit, GetId('i327'))
    elseif(nil ~= HasItem(killUnit, GetId('i218')) and GetItemCharges(HasItem(killUnit, GetId('i218'))) < 1500) then
        item = HasItem(killUnit, GetId('i218'))
    end
    if(GetItemTypeId(item) == GetId('i220') or GetItemTypeId(item) == GetId('i327') or GetItemTypeId(item) == GetId('i218'))then
        itemID = GetItemTypeId(item)
        type,value,count = GetCountAndTypeByItemID(itemID)
        tarCount = GetItemCharges(item)
        tarCount = tarCount + count
        SetItemCharges(item, tarCount) 
        lifeNum = GetUnitState(killUnit, UNIT_STATE_MAX_MANA) + count * value
        SetUnitState( killUnit, UNIT_STATE_MAX_MANA, lifeNum)
    end
end

--（双人闯关模式）
--单位死亡触发
function ItemUnitDeadAction_DoubleModle(killUnit)
    if nil == killUnit then
        return
    end
    local deathUnit = GetDyingUnit()
    local playerID = GetPlayerId(GetOwningPlayer(killUnit))

    local item = nil
    local itemID = nil
    local box
    local breakFlag


    local tarCount
    local count = 0
    local lifeNum
    local type
    local value

    ------------------------------------------------------------
    --魔焰之心or恐鳌之心or掠夺者之斧 
    if(nil ~= HasItem(killUnit, GetId('i330')) and GetItemCharges(HasItem(killUnit, GetId('i330'))) < 10000) then
        item = HasItem(killUnit, GetId('i330'))
    elseif(nil ~= HasItem(killUnit, GetId('i145')) and GetItemCharges(HasItem(killUnit, GetId('i145'))) < 5000) then
        item = HasItem(killUnit, GetId('i145'))
    elseif(nil ~= HasItem(killUnit, GetId('i147')) and GetItemCharges(HasItem(killUnit, GetId('i147'))) < 1500) then
        item = HasItem(killUnit, GetId('i147'))
    end
    if(GetItemTypeId(item) == GetId('i330') or GetItemTypeId(item) == GetId('i145') or GetItemTypeId(item) == GetId('i147'))then
        itemID = GetItemTypeId(item)
        type,value,count = GetCountAndTypeByItemID(itemID)
        tarCount = GetItemCharges(item)
        tarCount = tarCount + count
        SetItemCharges(item, tarCount) 
        lifeNum = GetUnitState(killUnit, UNIT_STATE_MAX_LIFE) + count * value
        SetUnitState( killUnit, UNIT_STATE_MAX_LIFE, lifeNum)
    end
    --血精石or玲珑心or振魂石
    if(nil ~= HasItem(killUnit, GetId('i220')) and GetItemCharges(HasItem(killUnit, GetId('i220'))) < 10000) then
        item = HasItem(killUnit, GetId('i220'))
    elseif(nil ~= HasItem(killUnit, GetId('i327')) and GetItemCharges(HasItem(killUnit, GetId('i327'))) < 5000) then
        item = HasItem(killUnit, GetId('i327'))
    elseif(nil ~= HasItem(killUnit, GetId('i218')) and GetItemCharges(HasItem(killUnit, GetId('i218'))) < 1500) then
        item = HasItem(killUnit, GetId('i218'))
    end
    if(GetItemTypeId(item) == GetId('i220') or GetItemTypeId(item) == GetId('i327') or GetItemTypeId(item) == GetId('i218'))then
        itemID = GetItemTypeId(item)
        type,value,count = GetCountAndTypeByItemID(itemID)
        tarCount = GetItemCharges(item)
        tarCount = tarCount + count
        SetItemCharges(item, tarCount) 
        lifeNum = GetUnitState(killUnit, UNIT_STATE_MAX_MANA) + count * value
        SetUnitState( killUnit, UNIT_STATE_MAX_MANA, lifeNum)
    end
--------------------------------------------------------------

    local ArrIndex = Find_Double_Modle_num(playerID)

    if -1 == ArrIndex then return end
    

    for i, playerID in pairs(Player_Index_Arr_Double[ArrIndex]) do
         item = nil
         itemID = nil
         box = Player_Build_Box[playerID + 1]
         breakFlag = false
        --破损的妖刀
        for i = 0, 5, 1 do
            item = UnitItemInSlot(box, i)
            if(nil ~= item) then
                itemID = GetItemTypeId(item)
                --破损的妖刀村正
                if(GetId('i131') == itemID) then
                    i131_Action2(box, deathUnit, item)
                    breakFlag = true
                --破损的妖刀竹光
                elseif(GetId('i133') == itemID) then
                    i133_Action2(box, deathUnit, item)
                    breakFlag = true
                --破损的妖刀鬼切
                elseif(GetId('i262') == itemID) then
                    i262_Action2(box, deathUnit, item)
                    breakFlag = true
                end
                if(breakFlag) then
                    break
                end
            end
        end

        if UnitIsHero(deathUnit) then
            breakFlag = false
    
            for i = 0, 5, 1 do
                item = UnitItemInSlot(box, i)
                if(nil ~= item) then
                    itemID = GetItemTypeId(item)
                    --妖力结晶
                    if GetId('i284') == itemID then
                        i284_Action(box, deathUnit, item)
                        breakFlag = true
                    end
                    if(breakFlag) then
                        break
                    end
                end
            end
        end
        
    end

end


--某种情况下单位攻击触发可以无CD的情况
function Item_Attack_Special(attacker, defUnit)
    local item = nil
    --完美的妖刀村正
    item = HasItem(attacker, GetId('i132'))
    if(nil ~= item and i132_Get_probability()) then
        i132_Skill(attacker, defUnit)
    end
    --妖刀村正进化
    item = HasItem(attacker, GetId('i350')) or HasItem(attacker, GetId('i351'))
    if(nil ~= item and CunZheng_Get_probability()) then
        CunZheng_Skill(attacker, defUnit)
    end
    --群星之怒
    if(nil ~= HasItem(attacker, GetId('i302')) and false == IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER)) then
        i302_Action(attacker, defUnit)
    end
end

--单位攻击触发
function Item_Attack_Action(attacker, defUnit)
    local item = nil
    --冰霜之眼
    item = HasItem(attacker, GetId('i149'))
    if(nil ~= item) then
        i149_Action(attacker, defUnit)
    end
    --斯嘉蒂之眼
    item = HasItem(attacker, GetId('i153'))
    if(nil ~= item) then
        i153_Action(attacker, defUnit)
    end
    --漩涡or雷神之锤
    if(nil ~= HasItem(attacker, GetId('i173')) or nil ~= HasItem(attacker, GetId('i177')) or nil ~= HasItem(attacker, GetId('i441')) ) then
        i173_Action(attacker, defUnit)
    end
    --无锋长剑
    if nil ~= HasItem(attacker, GetId('i008')) and 25 >= GetRandomInt(1, 100) then
        i008_Atk(attacker, defUnit)
    end
    --精灵木弓
    if((nil ~= HasItem(attacker, GetId('i204')) or nil ~= HasItem(attacker, GetId('i282'))) and false == IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER)) then
        i204_Action(attacker, defUnit)
    end
    --斩敌巨刃
    if(nil ~= HasItem(attacker, GetId('i316'))) then
        i316_Action(attacker, defUnit)
    end

    Item_Attack_Special(attacker, defUnit)
end
--单位释放技能
function Item_Skill_Action(unit,skillID)
    --IsUseless 指的是不能触发下面这些被动的装备
    if(IsWorker(unit) or IsBOX(unit) or IsUseless(skillID)) then
        return
    end

    --精气光环
    if(0 < GetUnitAbilityLevel(unit, GetId('B083'))
    or 0 < GetUnitAbilityLevel(unit, GetId('B084'))
    or 0 < GetUnitAbilityLevel(unit, GetId('B085'))
    or 0 < GetUnitAbilityLevel(unit, GetId('B086'))
    or 0 < GetUnitAbilityLevel(unit, GetId('B087'))
    or 0 < GetUnitAbilityLevel(unit, GetId('B088')))
    then
        A084_Action(unit)
    end

    local item = nil

    --等级压制-圣佑
    if(0 < GetUnitAbilityLevel(unit, GetId('P217')) and GetRandomInt(0, 100) < 70) then
        P217_Action(unit)
       -- DisplayTextToForce(GetPlayersAll(), "P217")
    end

    --静电场
    if(0 < GetUnitAbilityLevel(unit, GetId('A105'))) then
        A105_Action(unit)
    end

    --余震
    if(0 < GetUnitAbilityLevel(unit, GetId('A242'))) then
        A242_Action(unit)
    end

    --超负荷
    if(0 < GetUnitAbilityLevel(unit, GetId('A248'))) then
        A248_Action(unit)
    end

    if IsSomeUseless( skillID ) then
        return
    end

     --完美的妖刀竹光
    item = HasItem(unit, GetId('i134'))
    if(nil ~= item and i134_Get_probability()) then
         i134_Skill()
    end
    --妖刀竹光升级
    item = HasItem(unit, GetId('i352')) or HasItem(unit, GetId('i353'))
    if(nil ~= item and ZhuGuang_Get_probability()) then
        ZhuGuang_Skill()
    end

    --羊刀 or 雪落法杖(本身不触发)
    item = (HasItem(unit, GetId('i202')) or HasItem(unit, GetId('i325')))
    if(nil ~= item and i202_Get_probability()) then
        i202_Skill()
    end

    --灰烬印记                                
    if(IsUnitType(unit, UNIT_TYPE_HERO) and (nil ~= HasItem(unit, GetId('i318')) or nil ~= HasItem(unit, GetId('i319')) or nil ~= HasItem(unit, GetId('i320')))) then
        i318_AddSign(unit)
    end

    --慧光印记                                
    if(IsUnitType(unit, UNIT_TYPE_HERO) and nil ~= HasItem(unit, GetId('i279'))) then
        i279_AddSign(unit)
    end


end

function Item_Use()
    local useItem = GetManipulatedItem()
    local unit = GetManipulatingUnit()
    local item = nil

    if(GetItemTypeId(useItem) == GetId('i411')) then
        item = HasItem(unit, GetId('i401'))
        if(nil ~= item) then
            RemoveItem(useItem)
            RemoveItem(item)
            BoxOpen_Action('i401', BOX_1_Drop)
            --刀圈夏季本 开箱专家
            Mall_ActivityTask_Update_Summer(GetOwningPlayer(unit),3,1)
            --刀圈夏季战令 宝箱达人
            Mall_ActivityTask_Update_Sum(GetOwningPlayer(unit),9,1)
        else
            DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00背包里没有1级宝箱。|r")
        end
    elseif(GetItemTypeId(useItem) == GetId('i412')) then
        item = HasItem(unit, GetId('i402'))
        if(nil ~= item) then
            RemoveItem(useItem)
            RemoveItem(item)
            BoxOpen_Action('i402', BOX_2_Drop)
            --刀圈夏季本 开箱专家
            Mall_ActivityTask_Update_Summer(GetOwningPlayer(unit),3,1)
            --刀圈夏季战令 宝箱达人
            Mall_ActivityTask_Update_Sum(GetOwningPlayer(unit),9,1)
        else
            DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00背包里没有2级宝箱。|r")
        end
    elseif(GetItemTypeId(useItem) == GetId('i413')) then
        item = HasItem(unit, GetId('i403'))
        if(nil ~= item) then
            RemoveItem(useItem)
            RemoveItem(item)
            BoxOpen_Action('i403', BOX_3_Drop)
            --刀圈夏季本 开箱专家
            Mall_ActivityTask_Update_Summer(GetOwningPlayer(unit),3,1)
            --刀圈夏季战令 宝箱达人
            Mall_ActivityTask_Update_Sum(GetOwningPlayer(unit),9,1)
        else
            DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00背包里没有3级宝箱。|r")
        end
    elseif(GetItemTypeId(useItem) == GetId('i414')) then
        item = HasItem(unit, GetId('i404'))
        if(nil ~= item) then
            RemoveItem(useItem)
            RemoveItem(item)
            BoxOpen_Action('i404', BOX_4_Drop)
            --刀圈夏季本 开箱专家
            Mall_ActivityTask_Update_Summer(GetOwningPlayer(unit),3,1)
            --刀圈夏季战令 宝箱达人
            Mall_ActivityTask_Update_Sum(GetOwningPlayer(unit),9,1)
        else
            DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00背包里没有4级宝箱。|r")
        end
    end

    --深渊礼包
    if(GetId('i237') == GetItemTypeId(useItem)) then
        RemoveItem(useItem)
        i237_Action(Item_Abyss_Open)
        return
    end
    --圣诞袜
    if(GetId('y006') == GetItemTypeId(useItem)) then
        y005_Action(unit)
        return
    --元旦礼盒
    elseif(GetId('y008') == GetItemTypeId(useItem)) then
        y007_Action(unit)
        return
    --新年礼包
    elseif(GetId('y010') == GetItemTypeId(useItem)) then
        y009_Action(unit)
        return
    --烟花
    elseif(GetId('y011') == GetItemTypeId(useItem)) then
        y011_Action(unit)
        return
    --回归礼包
    elseif(GetId('y013') == GetItemTypeId(useItem) or GetId('y014') == GetItemTypeId(useItem) ) then
        y013_Action(unit,useItem)
        return
    end



--[[     --十一活动
    if(GetItemTypeId(useItem) == GetId('y017'))then
        local random = GetRandomInt(1, 100)
        local randomGold   
        if(random > 97) then
            randomGold = GetRandomInt(1700, 1888)
        elseif(random > 80) then
            randomGold = GetRandomInt(1100, 1700)
        else
            randomGold = GetRandomInt(888, 1100)
        end
        
        SetPlayerState(GetOwningPlayer(unit), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(GetOwningPlayer(unit), PLAYER_STATE_RESOURCE_GOLD) + randomGold)
        DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00恭喜您从十一红包中开出金币：|r"..randomGold)
        return
    end ]]
end

function Item_Drop( )
    local unit = GetManipulatingUnit()
    local getItemID = GetItemTypeId(GetManipulatedItem())

    --装备被丢弃后取消忽略变强资格
    local itemIndex = IsInTable(GetManipulatedItem(), ignore_strong_item)
    if(-1 ~= itemIndex) then
        ignore_strong_item[itemIndex] = nil
    end
    --圣剑
    if(false == IsWorker(unit) and false == IsBOX(unit) and nil == HasItem(unit, GetId('i304')) and getItemID == GetId('i304')) then
        SetUnitState( unit, ConvertUnitState(0x25), GetUnitState(unit, ConvertUnitState(0x25)) + 0.2 )
        --DisplayTextToForce(GetPlayersAll(), "攻击间隔".. GetUnitState(unit, ConvertUnitState(0x25)))
        return
    end
    --海神三叉戟
    if(false == IsWorker(unit) and false == IsBOX(unit) and nil == HasItem(unit, GetId('i301')) and getItemID == GetId('i301')) then
        UnitRemoveAbility( unit, GetId("T541"))
        UnitRemoveAbility( unit, GetId("T542"))
        UnitRemoveAbility( unit, GetId("T543"))
        return
    end
    --巨人之戒
    if(false == IsWorker(unit) and false == IsBOX(unit) and nil == HasItem(unit, GetId('i007')) and getItemID == GetId('i007')) then
        UnitRemoveAbility( unit, GetId("I340"))
        UnitRemoveAbility( unit, GetId("I341"))
        UnitRemoveAbility( unit, GetId("I342"))

        local size = Get_UnitData_By_ID(GetUnitTypeId(unit), "modelScale")
        size = GetNumDecimal(size, 2)
        SetUnitScale(unit, size, size, size )
        i007_Close(unit)
        return
    end
    --深渊之剑
    if(false == IsWorker(unit) and false == IsBOX(unit) and nil == HasItem(unit, GetId('i457')) and getItemID == GetId('i457')) then
        UnitRemoveAbility( unit, GetId("I444"))
        UnitRemoveAbility( unit, GetId("I445"))
        UnitRemoveAbility( unit, GetId("I446"))
        return
    end

    --碎星弩炮 这里要小心类似于巨魔和TB这种能切换攻击形态的英雄  --前面的人写的备注也妹处理啊，应该没问题
    if(false == IsBOX(unit) and false == IsWorker(unit) and nil == HasItem(unit, GetId('i459')) and getItemID == GetId('i459')) then
        UnitRemoveAbility( unit, GetId("I447"))
        UnitRemoveAbility( unit, GetId("I448"))
        UnitRemoveAbility( unit, GetId("I449"))
        UnitRemoveAbility( unit, GetId("I450"))
        UnitRemoveAbility( unit, GetId("I451"))
        UnitRemoveAbility( unit, GetId("I452"))
        UnitRemoveAbility( unit, GetId("I453"))
        UnitRemoveAbility( unit, GetId("I454"))
        return
    end

    --无锋长剑 这里要小心类似于巨魔和TB这种能切换攻击形态的英雄  --前面的人写的备注也妹处理啊，应该没问题
    if(false == IsBOX(unit) and false == IsWorker(unit) and nil == HasItem(unit, GetId('i008')) and getItemID == GetId('i008') and IsUnitType(unit, UNIT_TYPE_MELEE_ATTACKER) ) then
            SetUnitState( unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) - 200 )
            if 3 ~= GAME_ENDLESS_TYPE then
                SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) - 200)
            end
    end
    --魔龙枪  这里要小心类似于巨魔和TB这种能切换攻击形态的英雄
    if(false == IsBOX(unit) and false == IsWorker(unit) and nil == HasItem(unit, GetId('i282')) and getItemID == GetId('i282')) then
        if(false == IsUnitType(unit, UNIT_TYPE_MELEE_ATTACKER)) then
            SetUnitState( unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) - 200 )
            if 3 ~= GAME_ENDLESS_TYPE then
                SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) - 200)
            end
        else
            SetUnitState( unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) - 100 )
            if 3 ~= GAME_ENDLESS_TYPE then
                SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) - 100)
            end
        end
    end

    --丢弃神杖
    if(false == IsWorker(unit) and false == IsBOX(unit) and false == Has_A_Item(unit) and getItemID == GetId(A_ITEM_ID)) then
        Drop_A_Item(unit)
    end
    --魔焰之心
    if(false == IsWorker(unit) and false == IsBOX(unit) and GetId('i330') == getItemID and nil == HasItem(unit, getItemID)) then
        i330_Close(unit)
    end
    --永恒之物
    if(false == IsWorker(unit) and false == IsBOX(unit) and GetId('i332') == getItemID and nil == HasItem(unit, getItemID)) then
        i332_Close(unit)
    end

    --加血或者加蓝的物品捡起来或者得到时减去属性
    local tarCount
    if(false == IsBOX(unit) and false == IsWorker(unit) and -1 ~= IsInTable(getItemID, Item_Inherit_Charges))then
        tarCount = GetItemCharges(GetManipulatedItem())
        if(tarCount > 0) then
            local type = ""
            local value = 0
            type,value = GetCountAndTypeByItemID(getItemID)
            if("life" == type) then 
                SetUnitState( unit, UNIT_STATE_MAX_LIFE, GetUnitState(unit, UNIT_STATE_MAX_LIFE) - value * tarCount)
            elseif("mana" == type) then
                SetUnitState( unit, UNIT_STATE_MAX_MANA, GetUnitState(unit, UNIT_STATE_MAX_MANA) - value * tarCount)
            end
        end
        return
    end

    --同步提尔系列的装备攻速  暂定该单位学习了熊灵伙伴且召唤了小熊
    if(0 < GetUnitAbilityLevel(unit, GetId('A125'))) then
        local index = GetUnitUserData(unit)
        local temp = DeLuYi_XiongLingHuoBan[index]
        if(nil ~= temp) then
            
            local item = HasItem(unit, GetId('i337')) 
            if(nil == item and getItemID == GetId('i337')) then
                SetUnitState( temp, ConvertUnitState(0x51), GetUnitState( temp, ConvertUnitState(0x51) ) - 1.2 )
                return
            end

            item = HasItem(unit, GetId('i243')) or HasItem(unit, GetId('i249')) or HasItem(unit, GetId('i250')) 
            if(nil == item and (getItemID == GetId('i243') or getItemID == GetId('i249') or getItemID == GetId('i250'))) then
                SetUnitState( temp, ConvertUnitState(0x51), GetUnitState( temp, ConvertUnitState(0x51) ) - 0.4 )
                return
            end

            item = HasItem(unit, GetId('i245')) or HasItem(unit, GetId('i251')) or HasItem(unit, GetId('i252')) 
            if(nil == item and (getItemID == GetId('i245') or getItemID == GetId('i251') or getItemID == GetId('i252'))) then
                SetUnitState( temp, ConvertUnitState(0x51), GetUnitState( temp, ConvertUnitState(0x51) ) - 0.4 )
                return
            end

            item = HasItem(unit, GetId('i247')) or HasItem(unit, GetId('i253')) or HasItem(unit, GetId('i254')) 
            if(nil == item and (getItemID == GetId('i247') or getItemID == GetId('i253') or getItemID == GetId('i254'))) then
                SetUnitState( temp, ConvertUnitState(0x51), GetUnitState( temp, ConvertUnitState(0x51) ) - 0.4 )
                return
            end

            item = HasItem(unit, GetId('i247'))
            if(nil == item and getItemID == GetId('i247')) then
                SetUnitState( temp, ConvertUnitState(0x51), GetUnitState( temp, ConvertUnitState(0x51) ) - 0.3 )
                return
            end

            item = HasItem(unit, GetId('i242'))
            if(nil == item and getItemID == GetId('i242')) then
                SetUnitState( temp, ConvertUnitState(0x51), GetUnitState( temp, ConvertUnitState(0x51) ) - 0.2 )
                return
            end
        end  
    end
end

local Order_Attacker = {}
local Order_Def = {}
local Order_Loc = {}
local Order_Item = {}
local Order_Timer = {}

local function OrderToUnitTimerToRun()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, Order_Timer)
    local attacker = Order_Attacker[index]
    local defUnit = Order_Def[index]
    UnitUseItemTarget( attacker, Order_Item[index], defUnit )
    DestroyTimer(timer)
    Order_Attacker[index] = nil
    Order_Def[index] = nil
    Order_Timer[index] = nil
    Order_Item[index] = nil
end

local function OrderToLocTimerToRun()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, Order_Timer)
    local attacker = Order_Attacker[index]
    local loc = Order_Loc[index]
    UnitUseItemPointLoc( attacker, Order_Item[index], loc )
    DestroyTimer(timer)
    Order_Attacker[index] = nil
    Order_Loc[index] = nil
    Order_Timer[index] = nil
    Order_Item[index] = nil
end

local function OrderToItem(attacker, item, target)
    local timer = CreateTimer()
    local index = AddArrAny(Order_Timer, timer)
    Order_Attacker[index] = attacker
    Order_Def[index] = target
    Order_Item[index] = item
    TimerStart(timer, 0, false, OrderToUnitTimerToRun)
end
local function OrderToLocItem(attacker, item, loc)
    local timer = CreateTimer()
    local index = AddArrAny(Order_Timer, timer)
    Order_Attacker[index] = attacker
    Order_Loc[index] = loc
    Order_Item[index] = item
    TimerStart(timer, 0, false, OrderToLocTimerToRun)
end

function Item_Auto_Use( unitG )
    local attacker = GetAttacker()
    local loc_x = GetUnitX(attacker)
    local loc_y = GetUnitY(attacker)
    local item = nil
    --死灵书
    item = HasItem(attacker, GetId('i196')) or HasItem(attacker, GetId('i195')) 
            or HasItem(attacker, GetId('i194')) or HasItem(attacker, GetId('i193'))
    if(Unit_Item_Has_Cool_Down(attacker, item, GetId('I207'))) then  
        UnitUseItem(attacker, item)
    end
    --灵魂之戒
    item = HasItem(attacker, GetId('i238'))
    if(Unit_Item_Has_Cool_Down(attacker, item, GetId('I245'))) then  
        UnitUseItem(attacker, item)
        --DisplayTextToAll("灵魂", 1)
    end

    --幻影斧
    item = HasItem(attacker, GetId('i272'))
    if(Unit_Item_Has_Cool_Down(attacker, item, GetId('I266'))) then  
        UnitUseItem(attacker, item)
        --DisplayTextToAll("灵魂", 1)
    end

    --幻影匕首
    item = HasItem(attacker, GetId('i274'))
    if(Unit_Item_Has_Cool_Down(attacker, item, GetId('I267'))) then  
        UnitUseItem(attacker, item)
        --DisplayTextToAll("灵魂", 1)
    end

    --紫苑和血棘
    if (1 == Game_Mode) then
        item = HasItem(attacker, GetId('i224')) or HasItem(attacker, GetId('i226')) 
        if(Unit_Item_Has_Cool_Down(attacker, item, GetId('I219')))then
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 750, null)
            tarGetUnit = hasHero(unitG)
            if (nil ~= tarGetUnit) then
                OrderToItem(attacker,item,tarGetUnit)
            end
            GroupClear(unitG)
        end
    end

    --琥珀净瓶
    item = HasItem(attacker, GetId('i276'))
    if(Unit_Item_Has_Cool_Down(attacker, item, GetId('I270')))then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 950, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit and -1 == IsInTable(tarGetUnit, i276_DefUnit)) then
            OrderToItem(attacker,item,tarGetUnit)
        end
        GroupClear(unitG)
    end

    --冥火诅咒
    item = HasItem(attacker, GetId('i281'))
    if(Unit_Item_Has_Cool_Down(attacker, item, GetId('I285')))then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 900, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToItem(attacker,item,tarGetUnit)
        end
        GroupClear(unitG)
    end
    --缚灵锤
    item = HasItem(attacker, GetId('i441'))
    if(Unit_Item_Has_Cool_Down(attacker, item, GetId('I100')))then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 900, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToItem(attacker,item,tarGetUnit)
        end
        GroupClear(unitG)
    end
    --雪落法杖
    item = HasItem(attacker, GetId('i325'))
    if(Unit_Item_Has_Cool_Down(attacker, item, GetId('I243')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800 , null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
           targetLoc = GetUnitLoc(tarGetUnit)
           OrderToLocItem( attacker, item, targetLoc )
          --DisplayTextToAll("雪落" ,1)
        end
        GroupClear(unitG)
    end

    --净魂战锤
    item = HasItem(attacker, GetId('i452'))
    if(Unit_Item_Has_Cool_Down(attacker, item, GetId('I338')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLocItem( attacker, item, targetLoc )
        end
        GroupClear(unitG)
    end

    --幽冥书
    item = HasItem(attacker, GetId('i341'))
    if(Unit_Item_Has_Cool_Down(attacker, item, GetId('I292'))) then  
        UnitUseItem(attacker, item)
    end
    --幻术师披风
    item = HasItem(attacker, GetId('i343'))
    if(Unit_Item_Has_Cool_Down(attacker, item, GetId('I295'))) then  
        UnitUseItem(attacker, item)
    end
end
local function CheckItemSR( item )
    if(13 == GetItemLevel(item)) then
        return true
    end
    return false
end
local function CheckItemR( item )
    if(12 == GetItemLevel(item)) then
        return true
    end
    return false
end

local function TuPo_Check(unit)
    local changeItems = {}
    local soltIndex = 0
    local item
    while(6 > soltIndex and 5 > #changeItems) do
        item = UnitItemInSlot(unit, soltIndex)
        if(nil ~= item and GetId("v099") == GetItemTypeId(item)) then
            changeItems[#changeItems + 1] = item
        end
        soltIndex = soltIndex + 1
    end
    return changeItems
end

local function Rshop_Check(unit)
    local changeItems = {}
    local soltIndex = 0
    local item
    while(6 > soltIndex and 5 > #changeItems) do
        item = UnitItemInSlot(unit, soltIndex)
        if(nil ~= item and CheckItemR(item)) then
            changeItems[#changeItems + 1] = item
        end
        soltIndex = soltIndex + 1
    end
    return changeItems
end
local function SRshop_Check(unit)
    local changeItems = {}
    local soltIndex = 0
    local item
    while(6 > soltIndex and 5 > #changeItems) do
        item = UnitItemInSlot(unit, soltIndex)
        if(nil ~= item and CheckItemSR(item)) then
            changeItems[#changeItems + 1] = item
        end
        soltIndex = soltIndex + 1
    end
    return changeItems
end
--R卡兑换商店购买
--开局无限制兑换突破塔权限
local TUPO_CUR = {0,0,0,0}
local TUPO_MAX = 1
--v099
function Item_Rshop_Buy( )
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local itemID = GetItemTypeId(GetSoldItem())
    local player = GetOwningPlayer(unit)
    local playerIndex = GetPlayerId(player) + 1
    RemoveItem(GetSoldItem())
    if(nil == unit) then
        return
    end
    if(itemID == GetId('i400')) then
        if(GetLocalPlayer() == player) then
            --选择商店
            if(shop == Rshop1) then
                ClearSelection()
                SelectUnit(Rshop2, true)
            elseif(shop == Rshop2) then
                ClearSelection()
                SelectUnit(Rshop3, true)
            elseif(shop == Rshop3) then
                ClearSelection()
                SelectUnit(Rshop1, true)
            end
        end
        return
    end
    local changeItems
    if cur_monLv < 15 then
        if TUPO_CUR[playerIndex] >= TUPO_MAX then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00这局您已经使用过突破凭证了。|r")
            return
        end
        changeItems = TuPo_Check(unit)
        if(0 >= #changeItems) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00请确认背包里有一张突破凭证。|r")
            return
        end
        RemoveItem(changeItems[1])
        TUPO_CUR[playerIndex] = TUPO_CUR[playerIndex] + 1
    else
        changeItems = TuPo_Check(unit)
        if(0 >= #changeItems) then 
            changeItems = Rshop_Check(unit)
            if(5 > #changeItems) then
                DisplayTextToPlayer(player, 0, 0, "|cffffcc00请确认物品栏有5个R塔。|r")
                return
            end
            for i, v in pairs(changeItems) do
                RemoveItem(v)
            end
        else
            if TUPO_CUR[playerIndex] >= TUPO_MAX then
                DisplayTextToPlayer(player, 0, 0, "|cffffcc00这局您已经使用过突破凭证了。|r")
                return
            end
            RemoveItem(changeItems[1])
            TUPO_CUR[playerIndex] = TUPO_CUR[playerIndex] + 1
        end
    end
    UnitAddItem( unit, CreateItem(itemID, GetUnitX(unit), GetUnitY(unit)) )
    --刀圈冬季本  我要突破
    Mall_ActivityTask_Update_Winter(GetOwningPlayer(unit),7,1)
end

--自选天赋
local TF_COST_MAX = {0, 0, 0, 0}
local TF_COST_NUM = {0, 0, 0, 0}
local Ex_CUR = {0,0,0,0}  --兑换次数
local Ex_MAX = 1
function Item_TFshop_Buy()
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local itemID = GetItemTypeId(GetSoldItem())
    local player = GetOwningPlayer(unit)
    local playerIndex = GetPlayerId(player) + 1
    if(nil == unit) then
        return
    end

    if(itemID == GetId('i400')) then
        RemoveItem(GetSoldItem())
        if(GetLocalPlayer() == player) then
            --选择商店
            if(shop == TFShop1) then
                ClearSelection()
                SelectUnit(TFShop2, true)
            elseif(shop == TFShop2) then
                ClearSelection()
                SelectUnit(TFShop3, true)
            elseif(shop == TFShop3) then
                ClearSelection()
                SelectUnit(TFShop1, true)
            end
        end
        return
    end

    if Ex_CUR[playerIndex] >= Ex_MAX then
        RemoveItem(GetSoldItem())
        PlayerAddGold(player, 1500) 
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00这局您已经使用过自选天赋了。|r")
        return
    end
    if(TF_COST_NUM[playerIndex] >= TF_COST_MAX[playerIndex]) then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00您还没有获得自选天赋权限。|r")
        RemoveItem(GetSoldItem())
        PlayerAddGold(player, 1500) 
        return
    end 
    if cur_monLv < 11 then
        RemoveItem(GetSoldItem())
        PlayerAddGold(player, 1500) 
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00尚未到达规定开启波数，请第11回合后尝试。|r")
        return
    end

    Ex_CUR[playerIndex] = Ex_CUR[playerIndex] + 1
    TF_COST_NUM[playerIndex] = 1
end

--自选神器
local Sq_COST_MAX = {0, 0, 0, 0}
local Sq_COST_NUM = {0, 0, 0, 0}
local SqEx_CUR = {0,0,0,0}  --兑换次数
local SqEx_MAX = 1
function Item_Sqshop_Buy()
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local itemID = GetItemTypeId(GetSoldItem())
    local player = GetOwningPlayer(unit)
    local playerIndex = GetPlayerId(player) + 1
    if(nil == unit) then
        return
    end

    if SqEx_CUR[playerIndex] >= SqEx_MAX then
        RemoveItem(GetSoldItem())
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00这局您已经使用过自选神器了。|r")
        return
    end
    if(Sq_COST_NUM[playerIndex] >= Sq_COST_MAX[playerIndex]) then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00您还没有获得自选神器权限。|r")
        RemoveItem(GetSoldItem())
        return
    end
    if cur_monLv < 6 then
        RemoveItem(GetSoldItem())
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00尚未到达规定开启波数，请第6回合后尝试。|r")
        return
    end

    SqEx_CUR[playerIndex] = SqEx_CUR[playerIndex] + 1
    Sq_COST_NUM[playerIndex] = 1
end

--积分神秘商店购买
local Jifen_Shop_Arr = {
    [GetId("i430")] = GetId("i305"),
    [GetId("i431")] = GetId("i311"),
    [GetId("i432")] = GetId("i321"),
    [GetId("i433")] = GetId("i303"),
    [GetId("i434")] = GetId("i317"),
    [GetId("i435")] = GetId("i323"),
    [GetId("i436")] = GetId("i324"),
    [GetId("i437")] = GetId("i315"),
    [GetId("i438")] = GetId("i331"),
    [GetId("i439")] = GetId("i333"),
}
local player_flage_jifen = {0,0,0,0}

function JiFenItem_Shop_Buy( )
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local itemID = GetItemTypeId(GetSoldItem())
    local player = GetOwningPlayer(unit)
    local playerid = GetPlayerId(player) + 1
    local ItemGold = Get_ItemData_By_ID(itemID, "goldcost")
    local Need_fraction = 150

    RemoveItem(GetSoldItem())
    if(itemID == GetId('i400')) then
        if(GetLocalPlayer() == GetOwningPlayer(unit)) then
            --选择商店
            if(shop == JiFenItemshop) then
                ClearSelection()
                SelectUnit(JiFenItemshop2, true)
            elseif(shop == JiFenItemshop2) then
                ClearSelection()
                SelectUnit(JiFenItemshop, true)
            end
        end
        return
    end

    if(nil == unit) then
        return
    end
    if 0 ~= player_flage_jifen[playerid] then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00每局限定购买一件。|r")
        SetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + ItemGold)
        return
    end
    if Need_fraction > DZAPI_GetPlayerScroe(player) then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分不足，-jf查询积分。|r")
        SetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + ItemGold)
        return
    end
    
    itemID = Jifen_Shop_Arr[itemID]
    UnitAddItem( unit, CreateItem(itemID, GetUnitX(unit), GetUnitY(unit)) )
    DZAPI_Score_Cost(player, Need_fraction)
    player_flage_jifen[playerid] = 1
end

--橙色成品商店购买
function Item_Pshop_Buy( )
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local itemID = GetItemTypeId(GetSoldItem())

    if(nil == unit) then
        RemoveItem(GetSoldItem())
        return
    end
    if(itemID == GetId('i400')) then
        RemoveItem(GetSoldItem())
        if(GetLocalPlayer() == GetOwningPlayer(unit)) then
            --选择商店
            if(shop == Pshop1) then
                ClearSelection()
                SelectUnit(Pshop2, true)
            elseif(shop == Pshop2) then
                ClearSelection()
                SelectUnit(Pshop3, true)
            elseif(shop == Pshop3) then
                ClearSelection()
                SelectUnit(Pshop1, true)
            end
        end
        return
    end
    --UnitAddItem( unit, CreateItem(itemID, GetUnitX(unit), GetUnitY(unit)) )
end
--绿色成品商店购买
function Item_Ashop_Buy( )
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local itemID = GetItemTypeId(GetSoldItem())

    if(nil == unit) then
        RemoveItem(GetSoldItem())
        return
    end
    if(itemID == GetId('i400')) then
        RemoveItem(GetSoldItem())
        if(GetLocalPlayer() == GetOwningPlayer(unit)) then
            --选择商店
            if(shop == Ashop1) then
                ClearSelection()
                SelectUnit(Ashop2, true)
            elseif(shop == Ashop2) then
                ClearSelection()
                SelectUnit(Ashop1, true)
            end
        end
        return
    end
    --UnitAddItem( unit, CreateItem(itemID, GetUnitX(unit), GetUnitY(unit)) )
end
--蓝色成品商店购买
function Item_Bshop_Buy( )
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local itemID = GetItemTypeId(GetSoldItem())

    if(nil == unit) then
        RemoveItem(GetSoldItem())
        return
    end
    if(itemID == GetId('i400')) then
        RemoveItem(GetSoldItem())
        if(GetLocalPlayer() == GetOwningPlayer(unit)) then
            --选择商店
            if(shop == Bshop1) then
                ClearSelection()
                SelectUnit(Bshop2, true)
            elseif(shop == Bshop2) then
                ClearSelection()
                SelectUnit(Bshop3, true)
            elseif(shop == Bshop3) then
                ClearSelection()
                SelectUnit(Bshop1, true)
            end
        end
        return
    end
    --刀圈春季战令 磁暴步兵
    if(itemID == GetId('i173')) then
        Mall_ActivityTask_Update_Spring(GetOwningPlayer(unit),8,1)
    end
    
    --UnitAddItem( unit, CreateItem(itemID, GetUnitX(unit), GetUnitY(unit)) )
end

--商店购买
function Item_Zshop_Buy( )
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local player = GetOwningPlayer(unit)
    local playerID = GetPlayerId(player)
    local playerIndex = GetPlayerId(player) + 1
    local item = GetSoldItem()
    local itemID = GetItemTypeId(item)
    if(nil == unit) then
        RemoveItem(GetSoldItem())
        return
    end
    --刀圈春季战令 磁暴步兵
    if(itemID == GetId('i174')) then
        Mall_ActivityTask_Update_Spring(player,8,1)
    end 

    --未解封的妖力结晶
    if(itemID == GetId('i284')) then
        if nil == i284_BuyNum[playerIndex] then
            i284_BuyNum[playerIndex] = 0
        end
        if i284_BuyNum[playerIndex] >= 1 then
            RemoveItem(GetSoldItem())
            PlayerAddGold(player, 1300) 
            print_player(playerIndex - 1, SetTextColor("您本局已经购买过一次此类道具了！"))
            return
        end
        i284_BuyNum[playerIndex] = 1
        AddArrAny(ItemLock_ALL[playerIndex], item)
    end 
    --解封的妖力结晶
    if itemID == GetId('i285') then
        if cur_monLv < 36 then
            RemoveItem(GetSoldItem())
            PlayerAddGold(player, 80000) 
            print_player(playerIndex - 1, SetTextColor("该道具36波才开放购买。"))
            return
        end
        if nil == i284_BuyNum[playerIndex] then
            i284_BuyNum[playerIndex] = 0
        end
        if i284_BuyNum[playerIndex] >= 1 then
            RemoveItem(GetSoldItem())
            PlayerAddGold(player, 80000) 
            print_player(playerIndex - 1, SetTextColor("您本局已经购买过一次此类道具了！"))
            return
        end
        i284_BuyNum[playerIndex] = 1
    end 

    --觉醒石
    if itemID == GetId("i288") or itemID == GetId("i289") or itemID == GetId("i290") or itemID == GetId("i291") then
        RemoveItem(GetSoldItem())
        if GetOwningPlayer(shop) ~= player then
            DisplayTimedTextToPlayer(player, 0, 0, 3, "|cffffcc00请在自己的商店购买。|r")
            return
        end
        if nil == i288_BuyNum[playerIndex] then
            i288_BuyNum[playerIndex] = 0
        end
        local money = 100000-- * math.pow(2, i288_BuyNum[playerIndex])
        if i288_BuyNum[playerIndex] > 0 then
            for index = 1, i288_BuyNum[playerIndex] do
                money = money * 2
            end
        end

        if money <= GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) then
            PlayerAddGold(player, -money) 
            i288_BuyNum[playerIndex] = i288_BuyNum[playerIndex] + 1
            money = money * 2
            local text = "|cffffcc00所需金币：" .. money .. "|r|n对英雄使用，可以使英雄得到升华。|n|cff66CD00条件：英雄等级需要达到30级并处于突破状态。|n注：每次购买后价格翻倍。|r"
            -- japi.EXSetAbilityDataString(japi.EXGetUnitAbility(unit, GetId("i288")), playerIndex, 218, text)
            japi.EXSetItemDataString(itemID, 3, text)

            local itemNew = CreateItem(GetId('i292'), GetUnitX(unit), GetUnitY(unit))
            UnitAddItem(unit, itemNew)
            AddArrAny(ItemLock_ALL[playerIndex], itemNew)
        else
		    DisplayTextToPlayer(player, 0, 0, "|cffffcc00金币不足")
            return
        end
    end

    --阿哈利姆神石
    if itemID == GetId("i293") or itemID == GetId("i294") or itemID == GetId("i295") or itemID == GetId("i296") then
        RemoveItem(GetSoldItem())
        if GetOwningPlayer(shop) ~= player then
            DisplayTimedTextToPlayer(player, 0, 0, 3, "|cffffcc00请在自己的商店购买。|r")
            return
        end
        if nil == i297_BuyNum[playerIndex] then
            i297_BuyNum[playerIndex] = 0
        end
        local money = 100000-- * math.pow(2, i297_BuyNum[playerIndex])
        if i297_BuyNum[playerIndex] > 0 then
            for index = 1, i297_BuyNum[playerIndex] do
                money = money * 2
            end
        end

        if money <= GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) then
            PlayerAddGold(player, -money) 
            i297_BuyNum[playerIndex] = i297_BuyNum[playerIndex] + 1
            money = money * 2
            local text = "|cffffcc00所需金币：" .. money .. "|r|n用于觉醒英雄神杖技能，全属性+30。|n|cff66CD00条件：英雄等级需要达到30级并处于突破状态。|n注：每次购买后价格翻倍。|r"
            -- japi.EXSetAbilityDataString(japi.EXGetUnitAbility(unit, GetId("i288")), playerIndex, 218, text)
            japi.EXSetItemDataString(itemID, 3, text)

            local itemNew = CreateItem(GetId('i297'), GetUnitX(unit), GetUnitY(unit))
            UnitAddItem(unit, itemNew)
            AddArrAny(ItemLock_ALL[playerIndex], itemNew)
        else
		    DisplayTextToPlayer(player, 0, 0, "|cffffcc00金币不足")
            return
        end
    end
end

--比赛专用  比赛商城首发自选
local MATCH_COST_NUM = {0, 0, 0, 0}
local MATCH_COST_MAX = {0, 0, 0, 0}
function Item_Matchshop_Buy()
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local itemID = GetItemTypeId(GetSoldItem())
    local player = GetOwningPlayer(unit)
    local playerID = GetPlayerId(player)
    
    if(nil == unit) then
        RemoveItem(GetSoldItem())
        return
    end

    if(0 < MATCH_COST_NUM[playerID + 1]) then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00您这局已经换取过首发英雄了。|r")
        RemoveItem(GetSoldItem())
        return
    end

    if(MATCH_COST_NUM[playerID + 1] >= MATCH_COST_MAX[playerID + 1]) then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00您还没有获得开局SR兑换权限。|r")
        RemoveItem(GetSoldItem())
        return
    end

    if(itemID == GetId('i400')) then
        RemoveItem(GetSoldItem())
        if(GetLocalPlayer() == GetOwningPlayer(unit)) then
            --选择商店
            if(shop == MatchShop1) then
                ClearSelection()
                SelectUnit(MatchShop2, true)
            elseif(shop == MatchShop2) then
                ClearSelection()
                SelectUnit(MatchShop3, true)
            elseif(shop == MatchShop3) then
                ClearSelection()
                SelectUnit(MatchShop4, true)
            elseif(shop == MatchShop4) then
                ClearSelection()
                SelectUnit(MatchShop5, true)
            elseif(shop == MatchShop5) then
                ClearSelection()
                SelectUnit(MatchShop6, true)
            elseif(shop == MatchShop6) then
                ClearSelection()
                SelectUnit(MatchShop7, true)
            elseif(shop == MatchShop7) then
                ClearSelection()
                SelectUnit(MatchShop1, true)
            end
        end
        return
    end

    local changeItems = SRshop_Check(unit)
    if(0 >= #changeItems) then
        RemoveItem(GetSoldItem())
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00请确认背包里有一张SR卡。|r")
        return
    end
    RemoveItem(changeItems[1])

    MATCH_COST_NUM[playerID + 1] = 1
    --UnitAddItem( unit, CreateItem(itemID, GetUnitX(unit), GetUnitY(unit)) )
end
--这里需要加1
function SetMATCH_COST_MAX(playerID)
    MATCH_COST_MAX[playerID + 1] = 1
end

function SetTF_COST_MAX(playerID)
    TF_COST_MAX[playerID + 1] = 1
end

function SetSQ_COST_MAX(playerID)
    Sq_COST_MAX[playerID + 1] = 1
end

--SSR兑换限制 每人一局一个 
local FW_COST_NUM = {0, 0, 0, 0}
local SuiPian_150 = {0, 0, 0, 0}
local SuiPian_300 = {0, 0, 0, 0}
--积分兑换商店
function Item_Sshop_Buy( )
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local player = GetOwningPlayer(unit)
    local itemID = GetItemTypeId(GetSoldItem())
    local playerID = GetPlayerId(player)
    RemoveItem(GetSoldItem())
    if(nil == unit) then
        return
    end
    if(itemID == GetId('i400')) then
        if(GetLocalPlayer() == GetOwningPlayer(unit)) then
            --选择商店
            if(shop == Sshop1) then
                ClearSelection()
                SelectUnit(Sshop2, true)
            elseif(shop == Sshop2) then
                ClearSelection()
                SelectUnit(Sshop3, true)
            elseif(shop == Sshop3) then
                ClearSelection()
                SelectUnit(Sshop1, true)
            end
        end
        return
    end
    if(M_SCORE < DZAPI_GetPlayerScroe(player)) then
        DisplayTextToPlayer(GetOwningPlayer(unit), 0, 0, "|cffffcc00想要SSR？不存在的。|r")
        --RemoveUnit(unit)
        return
    end
    --斧王 
    if(itemID == GetId('i550')) then
        if(5 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到5级无法兑换。|r")
            return
        end
        if(0 < FW_COST_NUM[playerID + 1]) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您这局已经兑换过SSR了。|r")
            return
        end
        COST_FW = 100
        if(CheckPlayerHasShopItem(playerID, "SHOPITEM05") or DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("斧王1"))) or DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("武圣"))))then
            COST_FW = COST_FW * 0.6
        end
        if(COST_FW > DZAPI_GetPlayerScroe(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分不足（输入-jf查看当前积分）。|r")
            return
        end
        local changeItems = SRshop_Check(unit)
        if(0 >= #changeItems) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00请确认背包里有一张SR卡。|r")
            return
        end
        RemoveItem(changeItems[1])
        DZAPI_Score_Cost(player, COST_FW)
        UnitAddItem( unit, CreateItem(itemID, GetUnitX(unit), GetUnitY(unit)) )
        FW_COST_NUM[playerID + 1] = 1

        --刀圈春季本 一掷千金
        Mall_ActivityTask_Update(player,9,1)
    --蓝猫
    elseif(itemID == GetId('i544')) then
        if(8 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到8级无法兑换。|r")
            return
        end
        if(0 < FW_COST_NUM[playerID + 1]) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您这局已经兑换过SSR了。|r")
            return
        end
        COST_ST = 100
        if(CheckPlayerHasShopItem(playerID, "SHOPITEM51"))then
            COST_ST = COST_ST * 0.6
        end
        if(COST_ST > DZAPI_GetPlayerScroe(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分不足（输入-jf查看当前积分）。|r")
            return
        end
        local changeItems = SRshop_Check(unit)
        if(0 >= #changeItems) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00请确认背包里有一张SR卡。|r")
            return
        end
        RemoveItem(changeItems[1])
        DZAPI_Score_Cost(player, COST_ST)
        UnitAddItem( unit, CreateItem(itemID, GetUnitX(unit), GetUnitY(unit)) )
        FW_COST_NUM[playerID + 1] = 1

        --刀圈春季本 一掷千金
        Mall_ActivityTask_Update(player,9,1)
    --刷新球碎片1
    elseif(itemID == GetId('i360')) then
        if(15 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到15级无法兑换。|r")
            return
        end
        if(0 < SuiPian_150[playerID + 1]) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您这局已经兑换过了。|r")
            return
        end
        if(150 > DZAPI_GetPlayerScroe(player) and 40 > DZAPI_GetPlayerSkinPiece(player) ) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或皮肤碎片不足（输入-jf查看当前积分及皮肤碎片数量）。|r")
            return
        end
        if 40 <= DZAPI_GetPlayerSkinPiece(player) then
            DZAPI_SkinPiece_Cost(player, 40)
        elseif 150 <= DZAPI_GetPlayerScroe(player) then
            DZAPI_Score_Cost(player, 150)
        end
        SuiPian_150[playerID + 1] = 1
        --FrequencyMax[playerID + 1] = FrequencyMax[playerID + 1] + 1
        UpdateFrequencyMax(playerID)
        print_player(playerID, SetTextColor("兑换成功，神秘商店刷新碎片使用次数+1"))
    --刷新球碎片2
    elseif(itemID == GetId('i361')) then
        if(30 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到30级无法兑换。|r")
            return
        end
        if(0 < SuiPian_300[playerID + 1]) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您这局已经兑换过了。|r")
            return
        end
        if(300 > DZAPI_GetPlayerScroe(player)  and 80 > DZAPI_GetPlayerSkinPiece(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或皮肤碎片不足（输入-jf查看当前积分及皮肤碎片数量）。|r")
            return
        end
        if 80 <= DZAPI_GetPlayerSkinPiece(player) then
            DZAPI_SkinPiece_Cost(player, 80)
        elseif 300 <= DZAPI_GetPlayerScroe(player) then
            DZAPI_Score_Cost(player, 300)
        end
        SuiPian_300[playerID + 1] = 1
       -- FrequencyMax[playerID + 1] = FrequencyMax[playerID + 1] + 1
        UpdateFrequencyMax(playerID)
        print_player(playerID, SetTextColor("兑换成功，神秘商店刷新碎片使用次数+1"))
    --皮肤碎片换积分
    elseif(itemID == GetId('i850')) then
        if(20 > DZAPI_GetPlayerSkinPiece(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00皮肤碎片不足（输入-jf查看当前积分及皮肤碎片数量）。|r")
            return
        end
        DZAPI_SkinPiece_Cost(player, 20)
        DZAPI_SCROE_UPDATE(player, 100)
        print_player(playerID, SetTextColor("兑换成功，游戏积分+100"))
    --每周轮换的SSR
    elseif(itemID == GetId('i546')) then
        AddItemToStock(Sshop2, GetId("i546"), 1, 1)
        if(12 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到12级无法兑换。|r")
            return
        end
        --换了斧王的不能换 只能换一个SSR
        if(0 < FW_COST_NUM[playerID + 1]) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您这局已经兑换过SSR了。|r")
            return
        end
        COST_SSR = 100
        if(Turn_ID == "i501" and CheckPlayerHasShopItem(playerID, "SHOPITEM23"))then
            COST_SSR = COST_SSR * 0.6
        elseif(Turn_ID == "i509" and CheckPlayerHasShopItem(playerID, "SHOPITEM28"))then
            COST_SSR = COST_SSR * 0.6
        elseif(Turn_ID == "i510" and CheckPlayerHasShopItem(playerID, "SHOPITEM43"))then
            COST_SSR = COST_SSR * 0.6
        elseif(Turn_ID == "i508" and CheckPlayerHasShopItem(playerID, "SHOPITEM19"))then
            COST_SSR = COST_SSR * 0.6
        elseif(Turn_ID == "i506" and CheckPlayerHasShopItem(playerID, "SHOPITEM09"))then
            COST_SSR = COST_SSR * 0.6
        elseif(Turn_ID == "i504" and DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("无双魅影"))))then
            COST_SSR = COST_SSR * 0.6
        end
        if(COST_SSR > DZAPI_GetPlayerScroe(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分不足（输入-jf查看当前积分）。|r")
            return
        end
        local changeItems = SRshop_Check(unit)
        if(0 >= #changeItems) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00请确认背包里有一张SR卡。|r")
            return
        end
        RemoveItem(changeItems[1])
        DZAPI_Score_Cost(player, COST_SSR)
        UnitAddItem( unit, CreateItem(GetId(Turn_ID), GetUnitX(unit), GetUnitY(unit)) )
        SetItemDroppable( HasItem(unit,GetId(Turn_ID)), false )
        
        FW_COST_NUM[playerID + 1] = 1

        --刀圈春季本 一掷千金
        Mall_ActivityTask_Update(player,9,1)
    --霜之公爵
    elseif(itemID == GetId('s001')) then
        if(7 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到7级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("工人1")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(COST_WORKER1 > DZAPI_GetPlayerScroe(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分不足（输入-jf查看当前积分）。|r")
            return
        end
        DZAPI_Score_Buy_Forever_item(player, COST_WORKER1, Get_Model_Upgrade("工人1"))
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：霜之公爵。|r")
    --魂之猎手
    elseif(itemID == GetId('s002')) then
        if(8 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到8级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("工人2")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(COST_WORKER2 > DZAPI_GetPlayerScroe(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分不足（输入-jf查看当前积分）。|r")
            return
        end
        DZAPI_Score_Buy_Forever_item(player, COST_WORKER2, Get_Model_Upgrade("工人2"))
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：魂之猎手。|r")
    --虚空观察者
    elseif(itemID == GetId('s003')) then
        if(9 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到9级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("工人3")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(COST_WORKER3 > DZAPI_GetPlayerScroe(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分不足（输入-jf查看当前积分）。|r")
            return
        end
        DZAPI_Score_Buy_Forever_item(player, COST_WORKER3, Get_Model_Upgrade("工人3"))
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：虚空观察者。|r")
    --蚩尤
    elseif(itemID == GetId('s004')) then
        if(10 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到10级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("斯温1")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(COST_SV_1 > DZAPI_GetPlayerScroe(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分不足（输入-jf查看当前积分）。|r")
            return
        end
        DZAPI_Score_Buy_Forever_item(player, COST_SV_1, Get_Model_Upgrade("斯温1"))
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：蚩尤。|r")
    --赤色大将
    elseif(itemID == GetId('s005')) then
        if(10 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到10级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("斧王1")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(COST_FW_1 > DZAPI_GetPlayerScroe(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分不足（输入-jf查看当前积分）。|r")
            return
        end
        DZAPI_Score_Buy_Forever_item(player, COST_FW_1, Get_Model_Upgrade("斧王1"))
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：赤色大将。|r")
    --利爪熊将
    elseif(itemID == GetId('s006')) then
        if(10 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到10级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("利爪熊将")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= COST_LZXZ_P) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：利爪熊将。|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, COST_LZXZ_P, Get_Model_Upgrade("利爪熊将"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= COST_LZXZ) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：利爪熊将。|r")
            DZAPI_Score_Buy_Forever_item(player, COST_LZXZ, Get_Model_Upgrade("利爪熊将"))
            return
        else
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或者皮肤碎片不足（输入-jf查看当前积分与皮肤碎片）。|r")
        end
    --幻灵亡师
    elseif(itemID == GetId('s007')) then
        if(10 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到10级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("幻灵亡师")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(COST_HLWS > DZAPI_GetPlayerScroe(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分不足（输入-jf查看当前积分）。|r")
            return
        end
        DZAPI_Score_Buy_Forever_item(player, COST_HLWS, Get_Model_Upgrade("幻灵亡师"))
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：幻灵亡师。|r")
    --克劳德
    elseif(itemID == GetId('s008')) then
        if(10 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到10级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("克劳德")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= COST_JS1_P) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：克劳德。|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, COST_JS1_P, Get_Model_Upgrade("克劳德"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= COST_JS1) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：克劳德。|r")
            DZAPI_Score_Buy_Forever_item(player, COST_JS1, Get_Model_Upgrade("克劳德"))
            return
        else
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或者皮肤碎片不足（输入-jf查看当前积分与皮肤碎片）。|r")
        end
    --深海暴徒
    elseif(itemID == GetId('s009')) then
        if(10 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到10级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("深海暴徒")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= COST_DYR1_P) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：深海暴徒|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, COST_DYR1_P, Get_Model_Upgrade("深海暴徒"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= COST_DYR1) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：深海暴徒。|r")
            DZAPI_Score_Buy_Forever_item(player, COST_DYR1, Get_Model_Upgrade("深海暴徒"))
            return
        else
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或者皮肤碎片不足（输入-jf查看当前积分与皮肤碎片）。|r")
        end
    --恶灵骑士
    elseif(itemID == GetId('s010')) then
        if(5 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到5级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("恶灵骑士")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= COST_BRM1_P) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：恶灵骑士|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, COST_BRM1_P, Get_Model_Upgrade("恶灵骑士"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= COST_BRM1) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：恶灵骑士。|r")
            DZAPI_Score_Buy_Forever_item(player, COST_BRM1, Get_Model_Upgrade("恶灵骑士"))
            return
        else
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或者皮肤碎片不足（输入-jf查看当前积分与皮肤碎片）。|r")
        end
    --丛林之半神
    elseif(itemID == GetId('s011')) then
        if(5 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到5级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("丛林之半神")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= COST_CLBS_P) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：丛林之半神|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, COST_CLBS_P, Get_Model_Upgrade("丛林之半神"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= COST_CLBS) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：丛林之半神。|r")
            DZAPI_Score_Buy_Forever_item(player, COST_CLBS, Get_Model_Upgrade("丛林之半神"))
            return
        else
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或者皮肤碎片不足（输入-jf查看当前积分与皮肤碎片）。|r")
        end
    --六芒星
    elseif(itemID == GetId('s012')) then
        if(0 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到5级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("六芒星")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该光环。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= COST_SIXSTAR_P) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新光环：六芒星|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, COST_SIXSTAR_P, Get_Model_Upgrade("六芒星"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= COST_SIXSTAR) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新光环：六芒星|r")
            DZAPI_Score_Buy_Forever_item(player, COST_SIXSTAR, Get_Model_Upgrade("六芒星"))
            return
        else
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或者皮肤碎片不足（输入-jf查看当前积分与皮肤碎片）。|r")
        end
    --铁血将军
    elseif(itemID == GetId('s013')) then
        if(10 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到10级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("铁血将军")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= COST_TXJJ_P) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：铁血将军|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, COST_TXJJ_P, Get_Model_Upgrade("铁血将军"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= COST_TXJJ) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：铁血将军。|r")
            DZAPI_Score_Buy_Forever_item(player, COST_TXJJ, Get_Model_Upgrade("铁血将军"))
            return
        else
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或者皮肤碎片不足（输入-jf查看当前积分与皮肤碎片）。|r")
        end
    --暗礁守卫
    elseif(itemID == GetId('s014')) then
        if(10 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到10级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("暗礁守卫")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= COST_AJSW_P) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：暗礁守卫|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, COST_AJSW_P, Get_Model_Upgrade("暗礁守卫"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= COST_AJSW) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：暗礁守卫。|r")
            DZAPI_Score_Buy_Forever_item(player, COST_AJSW, Get_Model_Upgrade("暗礁守卫"))
            return
        else
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或者皮肤碎片不足（输入-jf查看当前积分与皮肤碎片）。|r")
        end
    elseif(itemID == GetId('s015')) then
        if(5 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到5级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("玛法里奥")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= COST_MFLA_P) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：玛法里奥|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, COST_MFLA_P, Get_Model_Upgrade("玛法里奥"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= COST_MFLA) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：玛法里奥。|r")
            DZAPI_Score_Buy_Forever_item(player, COST_MFLA, Get_Model_Upgrade("玛法里奥"))
            return
        else
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或者皮肤碎片不足（输入-jf查看当前积分与皮肤碎片）。|r")
        end
    elseif(itemID == GetId('s016')) then
        if(10 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到10级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("无双魅影")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= COST_WSMY_P) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：无双魅影|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, COST_WSMY_P, Get_Model_Upgrade("无双魅影"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= COST_WSMY) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：无双魅影。|r")
            DZAPI_Score_Buy_Forever_item(player, COST_WSMY, Get_Model_Upgrade("无双魅影"))
            return
        else
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或者皮肤碎片不足（输入-jf查看当前积分与皮肤碎片）。|r")
        end
    --红袍贤者
    elseif(itemID == GetId('s017')) then
        if(10 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到10级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("红袍贤者")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= COST_HPXZ_P) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：红袍贤者|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, COST_HPXZ_P, Get_Model_Upgrade("红袍贤者"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= COST_HPXZ) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：红袍贤者。|r")
            DZAPI_Score_Buy_Forever_item(player, COST_HPXZ, Get_Model_Upgrade("红袍贤者"))
            return
        else
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或者皮肤碎片不足（输入-jf查看当前积分与皮肤碎片）。|r")
        end
    --变体漩涡
    elseif(itemID == GetId('s018')) then
        if(5 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到5级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("变体漩涡")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= COST_BTXW_P) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：变体漩涡|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, COST_BTXW_P, Get_Model_Upgrade("变体漩涡"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= COST_BTXW) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：变体漩涡。|r")
            DZAPI_Score_Buy_Forever_item(player, COST_BTXW, Get_Model_Upgrade("变体漩涡"))
            return
        else
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或者皮肤碎片不足（输入-jf查看当前积分与皮肤碎片）。|r")
        end
    --勇士雷克萨
    elseif(itemID == GetId('s022')) then
        if(10 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到10级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("勇士雷克萨")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= COST_YSLKS_P) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：勇士雷克萨|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, COST_YSLKS_P, Get_Model_Upgrade("勇士雷克萨"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= COST_YSLKS) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：勇士雷克萨。|r")
            DZAPI_Score_Buy_Forever_item(player, COST_YSLKS, Get_Model_Upgrade("勇士雷克萨"))
            return
        else
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分或者皮肤碎片不足（输入-jf查看当前积分与皮肤碎片）。|r")
        end
    --ikun
    elseif(itemID == GetId('s024')) then
        if(3 > DZAPI_GetPlayerLv(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00地图等级不到3级无法兑换。|r")
            return
        end
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("ikun")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该皮肤。|r")
            return
        end
        if(COST_WORKER_IKUN > DZAPI_GetPlayerScroe(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00积分不足（输入-jf查看当前积分）。|r")
            return
        end
        DZAPI_Score_Buy_Forever_item(player, COST_WORKER_IKUN, Get_Model_Upgrade("ikun"))
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新皮肤：ikun。|r")
    end
end

local s020_gold = {}
local s021_wood = {}
local s023_gold = {}
function Item_Dshop_Buy( )
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local player = GetOwningPlayer(unit)
    local itemID = GetItemTypeId(GetSoldItem())
    local playerID = GetPlayerId(player)
    RemoveItem(GetSoldItem())
    if(nil == unit) then
        return
    end
    if(itemID == GetId('s019')) then
        if(DZAPI_Has_Model(player, GetId(Get_Model_Upgrade("刀圈一周年")))) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该工人称号。|r")
            return
        end
        if(DZAPI_GetPlayerSkinPiece(player) >= 0) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新工人称号：刀圈一周年|r")
            DZAPI_SkinPiece_Buy_Forever_item(player, 0, Get_Model_Upgrade("刀圈一周年"))
            return
        elseif(DZAPI_GetPlayerScroe(player) >= 0) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新工人称号：刀圈一周年。|r")
            DZAPI_Score_Buy_Forever_item(player, 0, Get_Model_Upgrade("刀圈一周年"))
            return
        end
    end
    if(itemID == GetId('s020')) then
        if(CheckPlayerHasShopItem(playerID, "SHOPITEM52") == false) then
            DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您没有金币礼包，领取失败。|r")
            return
        end
        if(nil ~= s020_gold[playerID]) then
            DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您已经领取过了。|r")
            return
        end
        s020_gold[playerID] = 0
        SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + 300)
        DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您获得了金币礼包赠送的300金币。|r")
    end
    if(itemID == GetId('s021')) then
        if(CheckPlayerHasShopItem(playerID, "SHOPITEM53") == false) then
            DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您没有木材礼包，领取失败。|r")
            return
        end
        if(nil ~= s021_wood[playerID]) then
            DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您已经领取过了。|r")
            return
        end
        s021_wood[playerID] = 0
        SetPlayerState( player, PLAYER_STATE_RESOURCE_LUMBER, GetPlayerState(player, PLAYER_STATE_RESOURCE_LUMBER) + 100)
        DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您获得了木材礼包赠送的100木材。|r")
    end
    if(itemID == GetId('s023')) then
        if(nil ~= s023_gold[playerID]) then
            DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您已经领取过了。|r")
            return
        end
        s023_gold[playerID] = 0
        SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + 100)
        DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您获得了大神有福利礼包赠送的100金币。|r")
    end
end

--挑战商店
function Item_BOSSShop_Buy()
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local player = GetOwningPlayer(unit)
    local itemID = GetItemTypeId(GetSoldItem())
    local playerID = GetPlayerId(player)
    
    --RemoveItemFromStock(shop, itemID)
    AddItemToStock(shop, itemID, 0, 1)
    if(IsInTable(shop, Player_BOSS_Shop) ~= playerID + 1) then
        RemoveItem(GetSoldItem())
        return
    end
    if(nil == unit) then
        RemoveItem(GetSoldItem())
        return
    end
    if(-1 ~= IsInTable(itemID, Shop_BOSS_Item_Arr)) then
        RemoveItemFromStock(shop, itemID)
        --UnitAddItem( unit, CreateItem(itemID, GetUnitX(unit), GetUnitY(unit)))
        return
    end
    RemoveItem(GetSoldItem())
end

--活动商店:
function Item_Actshop_Buy( )
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local player = GetOwningPlayer(unit)
    local itemID = GetItemTypeId(GetSoldItem())
    local playerID = GetPlayerId(player)
    RemoveItem(GetSoldItem())
    if(nil == unit) then
        return
    end
    if(false == IsWorker(unit)) then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00需要工人才能兑换，请确认兑换单位是工人。|r")
        return
    end
    if(itemID == GetId("y005")) then
        if(100 > DZAPI_GetPlayerScroeAct(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00新年积分不足无法兑换（输入-jf查看当前新年积分）。|r")
            return
        end
        DZAPI_ACT_SCORE_SET(player, -100)
        UnitAddItem( unit, CreateItem(GetId('y006'), GetUnitX(unit), GetUnitY(unit)))
        return
    elseif(itemID == GetId("y007")) then
        if(100 > DZAPI_GetPlayerScroeAct(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00新年积分不足无法兑换（输入-jf查看当前新年积分）。|r")
            return
        end
        DZAPI_ACT_SCORE_SET(player, -100)
        UnitAddItem( unit, CreateItem(GetId('y008'), GetUnitX(unit), GetUnitY(unit)))
        return
    --兑换新年礼包
    elseif(itemID == GetId("y009")) then
        if(100 <= DZAPI_GetPlayerScroeAct(player)) then
            DZAPI_ACT_SCORE_SET(player, -100)
            UnitAddItem( unit, CreateItem(GetId('y010'), GetUnitX(unit), GetUnitY(unit)))
            return
        elseif(20 <= DZAPI_GetPlayerSkinPiece(player)) then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00当前采用皮肤碎片兑换（新年积分不足）。|r")
            DZAPI_SkinPiece_Cost(player, 20)
            UnitAddItem( unit, CreateItem(GetId('y010'), GetUnitX(unit), GetUnitY(unit)))
            return
        elseif(100 <= DZAPI_GetPlayerScroe(player))then
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00当前采用游戏积分兑换（新年积分与皮肤碎片均不足）。|r")
            DZAPI_Score_Cost(player, 100)
            UnitAddItem( unit, CreateItem(GetId('y010'), GetUnitX(unit), GetUnitY(unit)))
            return
        end
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00新年积分、皮肤碎片、游戏积分全部不足无法兑换（输入-jf查看当前积分）。|r")
    end
end

----------------------商城英雄兑换商店-----------------------
local COST_SSR_NUM = {0, 0, 0, 0}
local Wshop_Item_Data = {
    --兑换按钮，获得的道具，对应商城id，名字，获取方式
    --获取方式：1-积分或商城 2-游戏宝箱 3-免费体验
    {"i549", "i506", "SHOPITEM10", "孙悟空", 1},
    {"i548", "i508", "SHOPITEM18", "宙斯", 1},
    {"i547", "i509", "SHOPITEM36", "末日使者", 1},
    {"i545", "i510", "SHOPITEM46", "幽鬼", 1},
    {"i543", "i511", "SHOPITEM64", "祈求者", 1},
    {"i542", "i505", "SHOPITEM80", "屠夫", 1},
    {"i541", "i512", {"SHOPITEM83", "BOXITEM023"}, "谜团", 2},
    {"i621", "i501", "BOXITEM001", "灵魂守卫", 2},
    {"i622", "i502", "BOXITEM002", "秀逗魔导士", 2},
    {"i623", "i513", "BOXITEM029", "牛头人酋长", 2},
    {"i624", "i514", "BOXITEM042", "地狱领主", 2},
    {"i625", "i515", "BOXITEM044", "冥界亚龙", 2},
    {"i626", "I504", "BOXITEM051", "幻影刺客", 2},
    {"i627", "I503", "BOXITEM052", "骷髅弓箭手", 2},
}
local BuyItemCount_Arr = {}

local function Wshop_BuyItem(unit, index)
    local player = GetOwningPlayer(unit)
    local playerID = GetPlayerId(player)
    local itemData = Wshop_Item_Data[index]
    local numArr = BuyItemCount_Arr[index]
    local changeItems = SRshop_Check(unit)
    local text = ""

    if 0 < numArr[playerID + 1] then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00您这局已经兑换过" .. itemData[4] .. "。|r")
        return
    end
    if SHOP_SSR_LIMIT < COST_SSR_NUM[playerID + 1] then
        if 36 > cur_monLv then
            text = "(36波开启)"
        elseif 41 > cur_monLv then
            text = "(41波开启)"
        end
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00尚未达到更多商城英雄开启波数"..text.."。|r")
        return
    end
    local flag = false
    if 3 == itemData[5] then
        flag = true
    else
        if "table" == type(itemData[3]) then
            for _, v in pairs(itemData[3]) do
                if CheckPlayerHasShopItem(playerID, v) then
                    flag = true
                    break
                end
            end
        else
            if CheckPlayerHasShopItem(playerID, itemData[3]) then
                flag = true
            end
        end
    end

    if not flag then
        if 1 == itemData[5] then
            text = "游戏商城购买或者去积分商店兑换。"
        else
            text = "游戏宝箱或者在地图宝箱内获取。"
        end
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00您当前没有‘" .. itemData[4] .. "’道具，请在" .. text)
        return
    end
    if(0 >= #changeItems) then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00请确认背包里有一张SR卡。|r")
        return
    end

    RemoveItem(changeItems[1])
    COST_SSR_NUM[playerID + 1] = COST_SSR_NUM[playerID + 1] + 1
    numArr[playerID + 1] = 1
    UnitAddItem(unit, CreateItem(GetId(itemData[1]), GetUnitX(unit), GetUnitY(unit)))
    DisplayTextToPlayer(player, 0, 0, "|cffffcc00兑换成功！|r")
    --刀圈春季本 一掷千金
    Mall_ActivityTask_Update(player,9,1)
end

function Item_Wshop_Buy( )
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local itemID = GetItemTypeId(GetSoldItem())
    RemoveItem(GetSoldItem())
    if nil == unit then return end

    for i, data in pairs(Wshop_Item_Data) do
        if itemID == GetId(data[1]) then
            BuyItemCount_Arr[i] = BuyItemCount_Arr[i] or {0,0,0,0}
            Wshop_BuyItem(unit, i)
            return
        end
    end
end

-------------------------赛季商店-------------------------
--用遗留珠购买
local function YLZ_BuyItem(player, price)
    local playerID = GetPlayerId(player)
    local key = "NUMITEM04"
    local num = CheckPlayerHasShopNumItem(playerID, key)
    if not price then price = 5 end

    if 0 >= price then
        return true
    elseif price <= num then
        --使用次数道具
        if PlayerUseShopNumItem(playerID, key, price) then
            num = CheckPlayerHasShopNumItem(playerID, key)
            local text = "|cff66CD00用于兑换历史赛季皮肤&赛季光环|r|n" .. SetTextColor("当前拥有：" .. num, 0)
            japi.EXSetAbilityDataString(japi.EXGetUnitAbility(Player_Build_Unit[playerID + 1], GetId("Q030")), playerID + 1, 218, text)
            return true
        end
    end
    DisplayTextToPlayer(player, 0, 0, "|cffffcc00遗留珠不足，无法兑换。|r")
    return false
end

-- 道具id，奖励id，名称，类型，状态，条件
-- 类型:皮肤、光环、翅膀、称号、装饰
-- 状态 1：远古赛季，可用遗留珠。 2：上一赛季，可兑换，可用遗留珠。 3：当前赛季or下一赛季，未开放
local RankShop_Item_Data = {
    {"f001", "S043", "桔梗", "皮肤", 1},
    {"f002", "S537", "第一赛季限定光环", "光环", 1},
    {"f003", "S013", "百鬼夜行", "皮肤", 1},
    {"f004", "S539", "第二赛季限定光环", "光环", 1},
    {"f005", "S212", "火焰领主", "皮肤", 1},
    {"f006", "S544", "第三赛季限定光环", "光环", 1},
    {"f008", "S044", "武圣", "皮肤", 1},
    {"f007", "S546", "第四赛季限定光环", "光环", 1},
    {"f009", "S322", "恐惧之主", "皮肤", 1},
    {"f010", "S548", "第五赛季限定光环", "光环", 1},
    {"f011", "S372", "烈焰之鳞", "皮肤", 1, {170, 170}},
    {"f012", "S536", "第六赛季限定光环", "光环", 1, {90, 90}},
    {"f013", "S452", "哪吒三太子", "皮肤", 1, {160, 160}},
    {"f014", "S538", "第七赛季限定光环", "光环", 1, {80, 80}},
    {"f015", "S842", "冰域狼王", "皮肤", 1, {160, 160}},
    {"f016", "S552", "第八赛季限定光环", "光环", 1, {90, 90}},
    {"f017", "S508", "暗黑小魔女", "皮肤", 1, {160, 160}},
    {"f018", "S555", "第九赛季限定光环", "光环", 1, {90, 90}},
    {"f019", "S646", "紫晶放逐者", "皮肤", 1, {160, 160}},
    {"f020", "S648", "第十赛季限定光环", "光环", 1, {80, 80}},
    {"f022", "S655", "阴阳双子", "皮肤", 1, {160, 160}},
    {"f021", "S654", "第十一赛季限定光环", "光环", 1, {80, 80}},
    {"f024", "S661", "森林灾劫", "皮肤", 1, {160, 160}},
    {"f023", "S660", "第十二赛季限定光环", "光环", 1, {80, 80}},
    {"f026", "S665", "魅魔女王", "皮肤", 1, {180, 180}},
    {"f025", "S663", "第十三赛季限定光环", "光环", 1, {100, 100}},
    {"f027", "S672", "丧尸来袭", "皮肤", 1, {180, 180}},
    {"f028", "S673", "第十四赛季限定光环", "光环", 1, {100, 100}},
    {"f029", "S679", "森林庇护", "皮肤", 1, {180, 180}},
    {"f030", "S677", "第十五赛季限定光环", "光环", 1, {100, 100}},
    {"f031", "S681", "第十六赛季限定光环", "光环", 1, {100, 100}},
    {"f032", "S682", "至尊宝", "皮肤", 1, {180, 180}},
    {"f033", "S683", "第十七赛季限定光环", "光环", 2, {100, 100}},
    {"f034", "S684", "弑神者", "皮肤", 2, {180, 180}},
}

local function RankShop_BuyItem(player, index)
    local itemData = RankShop_Item_Data[index]

    if DZAPI_Has_Model(player, GetId(itemData[2])) then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00您已经拥有该" .. itemData[4] .. "。|r")
        return
    end
    if 1 == itemData[5] then
        if not YLZ_BuyItem(player) then return end
    elseif 2 == itemData[5] then
        if itemData[6][1] > DZAPI_GetPlayerOld_One_Endless(player) or itemData[6][2] > DZAPI_GetPlayerOld_Team_Endless(player) then
            -- DisplayTextToPlayer(player, 0, 0, "|cffffcc00条件不足无法领取。（输入-wj查看上赛季无尽记录）|r")
            if not YLZ_BuyItem(player) then return end
        end
    elseif 3 == itemData[5] then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00兑换尚未开放，敬请期待。|r")
        return
    else
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00暂无获取途径。|r")
        return
    end

    DZAPI_Score_Buy_Forever_item(player, 0, itemData[2])
    DisplayTextToPlayer(player, 0, 0, "|cffffcc00恭喜解锁新" .. itemData[4] .. "：" .. itemData[3] .. "。|r")
end

--赛季皮肤商城
function Item_RankShop_Buy()
    local shop = GetSellingUnit()
    local unit = GetBuyingUnit()
    local player = GetOwningPlayer(unit)
    local itemID = GetItemTypeId(GetSoldItem())
    local playerID = GetPlayerId(player)
    RemoveItem(GetSoldItem())
    if nil == unit then return end

    if(itemID == GetId('i400')) then
        RemoveItem(GetSoldItem())
        if(GetLocalPlayer() == GetOwningPlayer(unit)) then
            --选择商店
            if(shop == RankShop_1) then
                ClearSelection()
                SelectUnit(RankShop_2, true)
            elseif(shop == RankShop_3) then
                ClearSelection()
                SelectUnit(RankShop_4, true)
            end
        end
        return
    end

    for i, data in pairs(RankShop_Item_Data) do
        if itemID == GetId(data[1]) then
            RankShop_BuyItem(player, i)
            return
        end
    end
end

--轮换SSR  炼金术士、祈求者、谜团、末日使者、骷髅弓箭手、幽鬼、灵魂守卫、宙斯、幻影刺客、孙悟空、秀逗魔导师、屠夫
function Init_Week_Turn_SSR()
    local Turn_Tower_SSR = {
        "i507",--炼金术士
        "i511",--祈求者
        "i512",--谜团
        "i509",--末日使者
        "i503",--骷髅弓箭手
        "i510",--幽鬼
        "i501",--灵魂守卫
        "i508",--宙斯
        "i504",--幻影刺客
        "i506",--孙悟空
        "i502",--秀逗魔导士
        "i505",--屠夫
        "i513",--牛头人酋长
        "i514",--地狱领主
        -- "i501",
        -- "i511",
        -- "i505",
        -- "i509",
        -- "i503",
        -- "i510",
        -- "i512",
        -- "i507",
        -- "i508",
        -- "i504",
        -- "i506",
        -- "i502"
    }
    --轮换SSR打印
    local Turn_SSR_Index = Jglobals.WeekTurn
    --轮换的数变量WeekTurn为根据变量转化的SSR卡ID
    if(1 > Turn_SSR_Index or #Turn_Tower_SSR < Turn_SSR_Index) then
        Turn_SSR_Index = 9
    end
    Turn_ID = Turn_Tower_SSR[Turn_SSR_Index]
    local Turn_Art = Get_ItemData_By_ID(GetId(Turn_ID),"Art")
    local Turn_Name = Get_ItemData_By_ID(GetId(Turn_ID),"Name")
    local Turn_Ubertip = Get_ItemData_By_ID(GetId(Turn_ID),"Ubertip")
    Turn_Ubertip = Turn_Name .. Turn_Ubertip .."|n|n|cffffcc00要求：消耗100点积分与一张任意SR卡。|r（只限当局使用）|n|cffffcc00需要地图等级12级以上|r"
    --设置图标
    japi.EXSetItemDataString(GetId("i546"), 1,Turn_Art)
    --设置扩展提示
    japi.EXSetItemDataString(GetId("i546"), 3,Turn_Ubertip)
    --设置名字
    japi.EXSetItemDataString(GetId("i546"), 4,Turn_Name)
    --给积分商店添加转换后的SSR
    AddItemToStock(Sshop2, GetId("i546"), 1, 1)
end

function Init_Item_Trig()
    local trig = CreateTrigger()
    TriggerRegisterPlayerUnitEventSimple( trig, Player(0), EVENT_PLAYER_UNIT_PICKUP_ITEM )
    TriggerRegisterPlayerUnitEventSimple( trig, Player(1), EVENT_PLAYER_UNIT_PICKUP_ITEM )
    TriggerRegisterPlayerUnitEventSimple( trig, Player(2), EVENT_PLAYER_UNIT_PICKUP_ITEM )
    TriggerRegisterPlayerUnitEventSimple( trig, Player(3), EVENT_PLAYER_UNIT_PICKUP_ITEM )
    TriggerAddCondition(trig, Condition(Item_Get))

    trig = CreateTrigger()
    TriggerRegisterPlayerUnitEventSimple( trig, Player(0), EVENT_PLAYER_UNIT_USE_ITEM )
    TriggerRegisterPlayerUnitEventSimple( trig, Player(1), EVENT_PLAYER_UNIT_USE_ITEM )
    TriggerRegisterPlayerUnitEventSimple( trig, Player(2), EVENT_PLAYER_UNIT_USE_ITEM )
    TriggerRegisterPlayerUnitEventSimple( trig, Player(3), EVENT_PLAYER_UNIT_USE_ITEM )
    TriggerAddCondition(trig, Condition(Item_Use))

    trig = CreateTrigger()
    TriggerRegisterPlayerUnitEventSimple( trig, Player(0), EVENT_PLAYER_UNIT_DROP_ITEM )
    TriggerRegisterPlayerUnitEventSimple( trig, Player(1), EVENT_PLAYER_UNIT_DROP_ITEM )
    TriggerRegisterPlayerUnitEventSimple( trig, Player(2), EVENT_PLAYER_UNIT_DROP_ITEM )
    TriggerRegisterPlayerUnitEventSimple( trig, Player(3), EVENT_PLAYER_UNIT_DROP_ITEM )
    TriggerAddCondition(trig, Condition(Item_Drop))
end

---------------------------自选妖刀礼包----------------------------------
local Dialog = nil
local YD_Flag = {0,0,0,0}
local function GetYaoDao(ItemID)
    local playerIndex = GetPlayerId(GetTriggerPlayer()) + 1
    if 0 ~= YD_Flag[playerIndex] then
        return
    end
    DestroyTimerDialog(Dialog)
    Dialog = nil
    local unit = Player_Build_Unit[playerIndex]
    local itemNew = CreateItem(ItemID, GetUnitX(unit), GetUnitY(unit))
    SetItemCharges(itemNew, 400)
    UnitAddItem(unit, itemNew)
    YD_Flag[playerIndex] = YD_Flag[playerIndex] + 1
end
local function Choose_YaoDao1()
    GetYaoDao(GetId('i131'))
end
local function Choose_YaoDao2()
    GetYaoDao(GetId('i133'))
end
local function Choose_YaoDao3()
    GetYaoDao(GetId('i262'))
end
function SelectItemYaoDao(player)
    Dialog = DialogCreate()
    DialogSetMessage(Dialog, "选择一把妖刀")
    local trig = CreateTrigger()
    TriggerRegisterDialogButtonEvent(trig, DialogAddButton(Dialog, "|cff66CD00破损的妖刀村正|r", 81))
    TriggerAddAction(trig, Choose_YaoDao1)
    trig = CreateTrigger()
    TriggerRegisterDialogButtonEvent(trig, DialogAddButton(Dialog, "|cff66CD00破损的妖刀竹光|r", 82))
    TriggerAddAction(trig, Choose_YaoDao2)
    trig = CreateTrigger()
    TriggerRegisterDialogButtonEvent(trig, DialogAddButton(Dialog, "|cff66CD00破损的妖刀鬼切|r", 83))
    TriggerAddAction(trig, Choose_YaoDao3)
    DialogDisplay(player, Dialog, true)
end

---------------------------------第二把刀----------------------------------
Dialog = nil
local YD_Flag_2 = {0,0,0,0}
local function GetYaoDao2(ItemID)
    local playerIndex = GetPlayerId(GetTriggerPlayer()) + 1
    if 0 ~= YD_Flag_2[playerIndex] then
        return
    end
    DestroyTimerDialog(Dialog)
    Dialog = nil
    local unit = Player_Build_Box[GetPlayerId(GetTriggerPlayer()) + 1]
    local itemNew = CreateItem(ItemID, GetUnitX(unit), GetUnitY(unit))
    UnitAddItem(unit, itemNew)
    YD_Flag_2[playerIndex] = YD_Flag_2[playerIndex] + 1
end
local function Choose2_YaoDao1()
    GetYaoDao2(GetId('i132'))
end
local function Choose2_YaoDao2()
    GetYaoDao2(GetId('i134'))
end
local function Choose2_YaoDao3()
    GetYaoDao2(GetId('i263'))
end
function SelectItemYaoDao_2(player)
    Dialog = DialogCreate()
    DialogSetMessage(Dialog, "选择一把妖刀")
    local trig = CreateTrigger()
    TriggerRegisterDialogButtonEvent(trig, DialogAddButton(Dialog, "|cff66CD00完美的妖刀村正|r", 81))
    TriggerAddAction(trig, Choose2_YaoDao1)
    trig = CreateTrigger()
    TriggerRegisterDialogButtonEvent(trig, DialogAddButton(Dialog, "|cff66CD00完美的妖刀竹光|r", 82))
    TriggerAddAction(trig, Choose2_YaoDao2)
    trig = CreateTrigger()
    TriggerRegisterDialogButtonEvent(trig, DialogAddButton(Dialog, "|cff66CD00完美的妖刀鬼切|r", 83))
    TriggerAddAction(trig, Choose2_YaoDao3)
    DialogDisplay(player, Dialog, true)
end
