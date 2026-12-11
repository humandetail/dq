local japi = require "jass.japi"
--掉装备逻辑
local Equipment = {"i340","i341","i342","i343","i344","i345"}

function i292_Equipment_drop(unit)
    local player = GetOwningPlayer(unit) 
    local playerID = GetPlayerId(player)
    local worker = Player_Build_Unit[playerID + 1]
    local itemID = Equipment[GetRandomInt(1, #Equipment)]
    local item = CreateItem(GetId(itemID), GetUnitX(worker), GetUnitY(worker)) 
    local itemList = {}
    if(Player(0) == player) then
        itemList = ItemLock_ALL[1]
    elseif(Player(1) == player) then
        itemList = ItemLock_ALL[2]
    elseif(Player(2) == player) then
        itemList = ItemLock_ALL[3]
    elseif(Player(3) == player) then
        itemList = ItemLock_ALL[4]
    end
    if nil ~= itemList then
        AddArrAny(itemList, item) 
    end
    local content = "|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00得到了<新年装备>|r" .. japi.EXGetItemDataString(GetId(itemID), 4) .. "|cffffcc00！恭喜！！！|r"
    DisplayTextToAll(content, 5)
    PingMinimap(GetUnitX(worker), GetUnitY(worker),5)
end

function i292_Acition(unit)
    local index = GetUnitUserData(unit)
    local attackspeed = R2I(GetHeroAgi(unit, true)/150) + 1
    if(4 < attackspeed)then
        attackspeed = 4
    end
    --召唤骷髅战士
    local temp1 = CreateUnit( GetOwningPlayer(unit), GetId('q085'), GetUnitX(unit) + 100,GetUnitY(unit) + 100, GetUnitFacing(unit))
    --骷髅战士的生存时间
    UnitApplyTimedLife(temp1, GetId("B233"), 60)
    --骷髅战士的射程
    SetUnitState( temp1, ConvertUnitState(0x16), 600 )
--[[     --骷髅战士的攻击力
    SetUnitState( temp1, ConvertUnitState(0x12), GetHeroStr(unit, true))
    --骷髅战士的攻击速度
    SetUnitState( temp1, ConvertUnitState(0x51), attackspeed)
    --骷髅战士关于召唤者的自定义值
    SetUnitUserData(temp1, index) ]]

    UnitBeComeEventHandler(unit, temp1)
    local temp2 = CreateUnit( GetOwningPlayer(unit), GetId('q085'), GetUnitX(unit) + 100,GetUnitY(unit) - 100, GetUnitFacing(unit))
    UnitApplyTimedLife(temp2, GetId("B233"), 60)
    SetUnitState( temp2, ConvertUnitState(0x16), 600 )
--[[     SetUnitState( temp2, ConvertUnitState(0x12), GetHeroStr(unit, true))
    SetUnitState( temp2, ConvertUnitState(0x51), attackspeed)
    SetUnitUserData(temp2, index) ]]

    UnitBeComeEventHandler(unit, temp2)
    --召唤骷髅弓箭手
    local temp3 = CreateUnit( GetOwningPlayer(unit), GetId('q086'), GetUnitX(unit) - 100,GetUnitY(unit) + 100, GetUnitFacing(unit))
    UnitApplyTimedLife(temp3, GetId("B233"), 60)
    SetUnitState( temp3, ConvertUnitState(0x16), 1000 )
--[[     SetUnitState( temp3, ConvertUnitState(0x12), GetHeroStr(unit, true))
    SetUnitState( temp3, ConvertUnitState(0x51), attackspeed)
    SetUnitUserData(temp3, index) ]]
    UnitBeComeEventHandler(unit, temp3)
    local temp4 = CreateUnit( GetOwningPlayer(unit), GetId('q086'), GetUnitX(unit) - 100,GetUnitY(unit) - 100, GetUnitFacing(unit))
    UnitApplyTimedLife(temp4, GetId("B233"), 60)
    SetUnitState( temp4, ConvertUnitState(0x16), 1000 )
--[[     SetUnitState( temp4, ConvertUnitState(0x12), GetHeroStr(unit, true))
    SetUnitState( temp4, ConvertUnitState(0x51), attackspeed)
    SetUnitUserData(temp4, index) ]]
    UnitBeComeEventHandler(unit, temp4)
end


function i295_Acition(unit)
    local index = GetUnitUserData(unit)
--[[     if(index ==  nil or index == -1) then
        index = GetUnitUserData(unit)
    end ]]
    local point = GetUnitLoc(unit)
    if 0 < GetUnitAbilityLevel(unit, GetId('A225')) then
        UnitAddAbility(unit, GetId("T298"))
    end
    --为了不让放出的分身与真身重合的处理
    local position1 = GetRandomInt(1, 360)
    local position2 = position1 - 60
    if(0 > position2)then
        position2 = position2 + 120
    end
    local temp1 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), PolarProjectionBJ(point, 100, position1), 0, 'I294',1, 1)
    SetUnitUserData(temp1, index) 
    IssueTargetOrderById(temp1, 852274, unit)
    local temp2 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), PolarProjectionBJ(point, 100, position2), 0, 'I294',1, 1)
    SetUnitUserData(temp2, index) 
    IssueTargetOrderById(temp2, 852274, unit)
    if 0 < GetUnitAbilityLevel(unit, GetId('A225')) then
        UnitRemoveAbility( unit, GetId('T298') )
    end
end