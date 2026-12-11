--给用错的返还道具
local function returnItem(item,worker)
    UnitAddItem( worker, CreateItem(item, GetUnitX(worker), GetUnitY(worker)) )
end

function I440_Acition(work, defUnit )
    local player = GetOwningPlayer(defUnit)
    --local playerid = GetPlayerId(GetOwningPlayer(work))

    if(player ~= GetOwningPlayer(work)) then
        --无法给别人用
        DisplayTextToPlayer(GetOwningPlayer(work), 0, 0, "|cffEE7621该物品无法对非自己的单位使用|r")
        returnItem(GetId('i724'), work)
        return
    end

    if GetUnitTypeId(defUnit) ~= GetId('n182') then
        DisplayTextToPlayer(GetOwningPlayer(work), 0, 0, "|cffEE7621该物品只能对树魔狂战士Max使用|r")
        returnItem(GetId('i724'), work)
        return
    end

    if( 20+ GetPlayerState(GetOwningPlayer(work), PLAYER_STATE_RESOURCE_FOOD_USED) > (GetPlayerState(GetOwningPlayer(work), PLAYER_STATE_FOOD_CAP_CEILING))) then
        DisplayTextToPlayer(GetOwningPlayer(work), 0, 0, "|cffEE7621人口不足|r")
        returnItem(GetId('i724'), work)
        return
    end
    local point = GetUnitLoc(defUnit)
    DropAllItemUnit(defUnit)
    RemoveUnit(defUnit)
    local renma = CreateUnitAtLoc(GetOwningPlayer(work), GetId("H080"), point, 270)
    anyBuildCompleteHandler(renma)
    Build_Cheak(renma, GetOwningPlayer(work))
end