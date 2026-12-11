DeLuYi_XiongLingHuoBan = {}
local DeLuYi_Item_Arr = {}
local DeLuYi_Times = {}

local DeLuYi_BB_Attack_AddNum = {}
local DeLuYi_BB_Cool_AddNum = {}

--同步提尔的效果
local function check_Action_Eff(unit, temp)
    --红
    if(nil == HasItem(unit, GetId('i250')) and nil == HasItem(unit, GetId('i249')) and nil == HasItem(unit, GetId('i243')) and nil == HasItem(unit, GetId('i337'))) then
        UnitRemoveAbility( temp, GetId('T085') )
    end
    --绿
    if(nil == HasItem(unit, GetId('i252')) and nil == HasItem(unit, GetId('i251')) and nil == HasItem(unit, GetId('i245')) and nil == HasItem(unit, GetId('i337'))) then
        UnitRemoveAbility( temp, GetId('T086') )
    end
    --蓝
    if(nil == HasItem(unit, GetId('i254')) and nil == HasItem(unit, GetId('i253')) and nil == HasItem(unit, GetId('i247')) and nil == HasItem(unit, GetId('i337'))) then
        UnitRemoveAbility( temp, GetId('T087') )
    end
end

local function DeLuYi_timer_Loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, DeLuYi_Times)
    local unit = Tower_ALL[index]
    local tempUnit = DeLuYi_XiongLingHuoBan[index]
 
    --小熊攻击力增加全属性的100%
    local addFlg = 0.8
    local item = HasItem(unit, GetId('i337'))
    if(nil ~= item) then
        addFlg = addFlg + 0.4
        if 1 == Game_Mode then
            addFlg = addFlg + 0.6
            --DisplayTextToForce(GetPlayersAll(), rate)
        end
    else
        item = HasItem(unit, GetId('i240')) or HasItem(unit, GetId('i243')) or HasItem(unit, GetId('i245')) or HasItem(unit, GetId('i247')) or 
                HasItem(unit, GetId('i249')) or HasItem(unit, GetId('i250')) or HasItem(unit, GetId('i251')) or HasItem(unit, GetId('i252')) or
                HasItem(unit, GetId('i253')) or HasItem(unit, GetId('i254'))
        if(nil ~= item) then
            addFlg = addFlg + 0.2
        end
    end
    if 0 < GetUnitAbilityLevel(unit, GetId('B280')) then
        addFlg = addFlg + 0.2
    end
    check_Action_Eff(unit,tempUnit)
    local atkNumAdd = math.floor(addFlg * (GetHeroStr(unit, true) + GetHeroAgi(unit, true) + GetHeroInt(unit, true)))

    if(atkNumAdd ~= DeLuYi_BB_Attack_AddNum[index]) then
        if(DeLuYi_BB_Attack_AddNum[index] ~= nil) then
            SetUnitState(tempUnit, ConvertUnitState(0x12), GetUnitState(tempUnit, ConvertUnitState(0x12)) - DeLuYi_BB_Attack_AddNum[index])
        end
        SetUnitState(tempUnit, ConvertUnitState(0x12), GetUnitState(tempUnit, ConvertUnitState(0x12)) + atkNumAdd)
        DeLuYi_BB_Attack_AddNum[index] = atkNumAdd
    end

    local coolNumAdd = DeLuYi_BB_Cool_AddNum[index]
    if(coolNumAdd ~= nil and false == Has_A_Item(unit)) then
        SetUnitState(tempUnit,ConvertUnitState(0x25), GetUnitState(tempUnit, ConvertUnitState(0x25)) + coolNumAdd)
        DeLuYi_BB_Cool_AddNum[index] = nil
    end
    --德鲁伊神杖
    if(Has_A_Item(unit) and coolNumAdd == nil) then
        coolNumAdd = 0.2
        SetUnitState(tempUnit, ConvertUnitState(0x25),GetUnitState(tempUnit, ConvertUnitState(0x25)) - coolNumAdd)
        DeLuYi_BB_Cool_AddNum[index] = coolNumAdd
    end
end

--创建熊灵伙伴
function A125_Action(tempUnit,index)
    --DisplayTextToForce(GetPlayersAll(), "创建了")
    SetUnitUserData(tempUnit, index)
    IssueImmediateOrder( tempUnit, "manashieldon" )
    local Item_Arr = DeLuYi_Item_Arr[index]
    if(Item_Arr ~= nil) then
        for i,v in pairs(Item_Arr) do
            UnitAddItem(tempUnit, v)
        end
    end
    if(nil ~= DeLuYi_XiongLingHuoBan[index]) then
        RemoveUnit(DeLuYi_XiongLingHuoBan[index])
    end
    DeLuYi_Item_Arr[index] = nil
    DeLuYi_XiongLingHuoBan[index] = tempUnit

    local timer = DeLuYi_Times[index]
    if(timer ~= nil) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 1, true, DeLuYi_timer_Loop)
    DeLuYi_Times[index] = timer
    
    local unit = Tower_ALL[index]
    local A127_Level = GetUnitAbilityLevel(unit, GetId("A127"))
    if(A127_Level > 0) then
        Little_Bear_Add(index,A127_Level)
    end
end

function A125_Remove(deathUnit)
    local index = GetUnitUserData(deathUnit)
    if(index == nil or index == -1) then
        return
    end
    local Item_Arr = {}
    local item 
    for i = 0, 5, 1 do
        item = UnitRemoveItemFromSlot(deathUnit, i)
        Item_Arr[i] = item
    end
    DeLuYi_Item_Arr[index] = Item_Arr
    DeLuYi_XiongLingHuoBan[index] = nil
    DeLuYi_BB_Attack_AddNum[index] = nil
    DeLuYi_BB_Cool_AddNum[index] = nil
end

--是不是熊灵伙伴
function IsXiongLingHuoBan( unit )
    if(GetUnitTypeId(unit) == GetId('n255') or GetUnitTypeId(unit) == GetId('n256') or GetUnitTypeId(unit) == GetId('n257') or GetUnitTypeId(unit) == GetId('n258') or GetUnitTypeId(unit) == GetId('n259') or GetUnitTypeId(unit) == GetId('n260')) then
        return true
    end
    return false
end

--德鲁伊本体被拆除
function A125_time_end(unit)
    local index = IsInTable(unit, Tower_ALL)
    local timer = DeLuYi_Times[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
        DropAllItemUnit(DeLuYi_XiongLingHuoBan[index])
        DeLuYi_Times[index] = nil
        DeLuYi_Item_Arr[index] = nil 
        DeLuYi_XiongLingHuoBan[index] = nil
        DeLuYi_BB_Attack_AddNum[index] = nil
        DeLuYi_BB_Cool_AddNum[index] = nil
    end
end