local i329_AddCount = 100
function i329_Action(unit,item)
    local tarCount = GetItemCharges(item)
    tarCount = tarCount + i329_AddCount
    SetItemCharges(item, tarCount) 
    --更换妖刀
    if(1400 <= tarCount) then
        local item_x = GetItemX(item)
        local item_y = GetItemY(item)
        local itemID = GetItemTypeId(item)
        local itemIDNew = ""
        --村正
        if(itemID == GetId('i131')) then
            itemIDNew = 'i132'
        --竹光
        elseif(itemID ==  GetId('i133')) then
            itemIDNew = 'i134'
        --鬼切
        elseif(itemID == GetId('i262')) then
            itemIDNew = 'i263'
        end
        local ifUnitHas = false
        if(UnitHasItem(unit, item)) then
            ifUnitHas = true
        end
        RemoveItem(item)
        local itemNew = CreateItem(GetId(itemIDNew), item_x, item_y)
        --如果被持有
        if(ifUnitHas) then
            UnitAddItem(unit, itemNew)
        end

        --刀圈春季本 妖刀炼魂
        Mall_ActivityTask_Update(GetOwningPlayer(unit),4,1)
    end
end