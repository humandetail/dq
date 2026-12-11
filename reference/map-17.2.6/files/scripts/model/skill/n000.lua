

local function N000_Destory(defUnit)
    local Price = GetUnitPointValue(defUnit)
    if(IsUnitType(defUnit, UNIT_TYPE_HERO))then
        Price = 2000
    end
    local sellGold = math.floor(0.8 * Price)
    local player = GetOwningPlayer(defUnit)
    SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + sellGold)
    CreateEffAtLoc("Abilities\\Spells\\Other\\Transmute\\PileofGold.mdl", GetUnitLoc(defUnit), 1, 1.4)


    --删除某些塔要进行的额外处理
    RemoveSomeUnit(defUnit)

    RemoveUnit(defUnit)
    DropAllItemUnit(defUnit)
end

function A000_Action(unit,defUnit)
    local player = GetOwningPlayer(unit)
    if  IsInTable(defUnit, Tower_ALL) ~= -1 and player == GetOwningPlayer(defUnit) and false == IsWorker(defUnit) and false == IsBOX(defUnit) then
        N000_Destory(defUnit)
    end
end

function N000_Action(unit)
    N000_Destory(unit)
end