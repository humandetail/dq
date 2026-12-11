
local function returnItem(worker)
    -- local num = GetItemCharges(HasItem(worker, GetId(item)))
    SetItemCharges(HasItem(worker, GetId('i297')), GetItemCharges(HasItem(worker, GetId('i297'))) + 1)
    -- UnitAddItem( worker, CreateItem(GetId(item), GetUnitX(worker), GetUnitY(worker)) )
end

function i297_AghanimStone(worker,unit)
    local player = GetOwningPlayer(worker)
    if(player ~= GetOwningPlayer(unit)) then
        --无法给别人用
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该物品无法对非自己的英雄使用。|r")
        returnItem(worker)
        return
    end
    if 0 < GetUnitAbilityLevel(unit, GetId('B304')) then
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该英雄已觉醒阿哈利姆神杖技能。|r")
        returnItem(worker)
        return
    end
    if 0 >= GetUnitAbilityLevel(unit, GetId('B015')) then
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该英雄尚未获得变强资格。|r")
        returnItem(worker)
        return
    end
    if 30 > GetUnitLevel(unit) then
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该英雄等级未到30级。|r")
        returnItem(worker)
        return
    end

    local skillID = GetId("P605")
    UnitAddAbility(unit, skillID)
    UnitMakeAbilityPermanent(unit, true, skillID)
    skillID = GetId("I353")
    UnitAddAbility(unit, skillID)
    UnitMakeAbilityPermanent(unit, true, skillID)

    Use_A_Item(unit)
end