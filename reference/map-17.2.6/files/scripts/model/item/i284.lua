local japi = require "jass.japi"
function i284_Action(killUnit, deathUnit, item)
    local addCount = 1
    local tarCount = GetItemCharges(item) + addCount
    if(45 <= tarCount) then
        RemoveItem(item)
        local itemNew = CreateItem(GetId('i285'), GetUnitX(killUnit), GetUnitY(killUnit))
        local player = GetOwningPlayer(killUnit)
        local playid = GetPlayerId(player) + 1

        AddArrAny(ItemLock_ALL[playid], itemNew)
        UnitAddItem( killUnit, itemNew)
        return
    end
    SetItemCharges(item, tarCount)
end


function I308_Action(unit, item, newitem)

    --更换妖刀
--[[     local item_x = GetItemX(tarItem)
    local item_y = GetItemY(tarItem) ]]
--[[     local ifUnitHas = false
    if(UnitHasItem(unit, tarItem)) then
        ifUnitHas = true
    end ]]
    --RemoveItem(tarItem)
    local itemNew = CreateItem(newitem, GetUnitX(unit), GetUnitX(unit))
    local player = GetOwningPlayer(unit)
    local playid = GetPlayerId(player) + 1
    AddArrAny(ItemLock_ALL[playid], itemNew)
    UnitAddItem(unit, itemNew)
    i284_UseNum[GetPlayerId(GetOwningPlayer(unit))] = 1
    if nil ~= GetPlayerNameStr(GetOwningPlayer(unit))  then
        local content = "|cffffcc00玩家|r" .. GetPlayerNameStr(GetOwningPlayer(unit)) .. "|cffffcc00使用了|r|cffEE7621妖力结晶|r|cffffcc00把|r" .. 
        japi.EXGetItemDataString(item, 4) .. "|cffffcc00升级为|r".."|cFFF00000"..japi.EXGetItemDataString(newitem, 4)
        DisplayTextToAll(content, 10)
    end
end