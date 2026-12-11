Skill_Item_Arr = {
    --装备技能                目标装备      升级后的装备    升级失败返还的装备(永痕闪电之类的)
    [GetId('I316')] = {GetId('i177'), GetId('i441'), GetId('i442'), "使用|cff66CD00【永恒闪电】|r将|cffEE7621雷神之锤|r升级为|cFFF00000缚灵锤|r！"},
    [GetId('I317')] = {GetId('i230'), GetId('i446'), GetId('i443'), "使用|cff66CD00【力量宝石】|r将|cffEE7621远行鞋|r升级为|cFFF00000盛势闪光|r！"},
    [GetId('I318')] = {GetId('i230'), GetId('i447'), GetId('i444'), "使用|cff66CD00【敏捷宝石】|r将|cffEE7621远行鞋|r升级为|cFFF00000迅疾闪光|r！"},
    [GetId('I319')] = {GetId('i230'), GetId('i448'), GetId('i445'), "使用|cff66CD00【智慧宝石】|r将|cffEE7621远行鞋|r升级为|cFFF00000秘奥闪光|r！"},
    [GetId('I334')] = {GetId('i217'), GetId('i450'), GetId('i449'), "使用|cff66CD00【湮灭之眼】|r将|cffEE7621强袭胸甲|r升级为|cFFF00000湮灭胸甲|r！"},
    [GetId('I336')] = {GetId('i209'), GetId('i452'), GetId('i451'), "使用|cff66CD00【净魂之魄】|r将|cffEE7621大狂战斧|r升级为|cFFF00000净魂战锤|r！"},
}



function Up_item_level(itemID, skillID, unit, tarItem)
     if nil ~= itemID and itemID == Skill_Item_Arr[skillID][1] then
        local itemNew = CreateItem(Skill_Item_Arr[skillID][2], GetUnitX(unit), GetUnitX(unit))
        RemoveItem(tarItem)
        UnitAddItem(unit, itemNew)
        local text = "|cffffcc00玩家|r" .. GetPlayerNameStr(GetOwningPlayer(unit)) ..Skill_Item_Arr[skillID][4]
        DisplayTextToAll(text, 10)
    else
        DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00只能升级正确的装备|r" )
        SetItemCharges(HasItem(unit, Skill_Item_Arr[skillID][3]), GetItemCharges(HasItem(unit, Skill_Item_Arr[skillID][3])) + 1)
    end

end