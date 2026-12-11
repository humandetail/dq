
local function returnItem(item,worker)
    -- local num = GetItemCharges(HasItem(worker, GetId(item)))
    SetItemCharges(HasItem(worker, GetId(item)), GetItemCharges(HasItem(worker, GetId(item))) + 1)
    -- UnitAddItem( worker, CreateItem(GetId(item), GetUnitX(worker), GetUnitY(worker)) )
end

function i288_JueXing(worker,unit)
    local player = GetOwningPlayer(worker)
    if(player ~= GetOwningPlayer(unit)) then
        --无法给别人用
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该物品无法对非自己的英雄使用。|r")
        returnItem('i292',worker)
        return
    end
    if GetHeroJueXingState(unit) then
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该英雄已觉醒。|r")
        returnItem('i292',worker)
        return
    end
    if 0 >= GetUnitAbilityLevel(unit, GetId('B015')) then
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该英雄尚未获得变强资格。|r")
        returnItem('i292',worker)
        return
    end
    if 30 > GetUnitLevel(unit) then
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621该英雄等级未到30级。|r")
        returnItem('i292',worker)
        return
    end

    local Dialog = DialogCreate()
    DialogSetMessage(Dialog, "请选择觉醒的方向")
    local trig
    local text = ""
    local skillID
    for i = 1, 4 do
        trig = CreateTrigger()
        if 1 == i then
            text = "|cffcccc00+100力量|r"
        elseif 2 == i then
            text = "|cffcccc00+100敏捷|r"
        elseif 3 == i then
            text = "|cffcccc00+100智力|r"
        elseif 4 == i then
            text = "|cffcccc00+500攻击力|r"
        end
        TriggerRegisterDialogButtonEvent(trig, DialogAddButton(Dialog, text, 80 + i))
        TriggerAddAction(trig, function()
            DestroyTrigger(trig)
            DialogDestroy(Dialog)

            skillID = GetId("P" .. 600 + i)
            UnitAddAbility( unit, skillID)
            UnitMakeAbilityPermanent( unit, true, skillID)
            skillID = GetId("I" .. 347 + i)
            UnitAddAbility( unit, skillID)
            UnitMakeAbilityPermanent( unit, true, skillID)
        end)
    end
    DialogDisplay(player, Dialog, true)
end

function GetHeroJueXingState(unit)
    if 0 < GetUnitAbilityLevel(unit, GetId('B300')) or 
        0 < GetUnitAbilityLevel(unit, GetId('B301')) or 
        0 < GetUnitAbilityLevel(unit, GetId('B302')) or 
        0 < GetUnitAbilityLevel(unit, GetId('B303')) then
            return true
    end
    return false
end