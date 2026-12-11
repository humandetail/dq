function N700_Action(unit)
    local PlayerId = GetConvertedPlayerId(GetOwningPlayer(unit))
    local RemoveArr
    if(PlayerId == 1)then
        RemoveArr = SR_RenMa_1
    elseif(PlayerId == 2)then
        RemoveArr = SR_RenMa_2
    elseif(PlayerId == 3)then
        RemoveArr = SR_RenMa_3
    elseif(PlayerId == 4)then
        RemoveArr = SR_RenMa_4
    else
        return
    end
    local number = 0
    for i,v in pairs(RemoveArr) do
        if nil ~= v and GetUnitState(v,UNIT_STATE_LIFE) > 0 then
            number = number + 1
        end
    end
    if((20 - number*5) + GetPlayerState(GetOwningPlayer(unit), PLAYER_STATE_RESOURCE_FOOD_USED) > (GetPlayerState(GetOwningPlayer(unit), PLAYER_STATE_FOOD_CAP_CEILING))) then
        DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00人口不足。|r" )
        return
    end
    local point = GetUnitLoc(unit)
    for i,v in pairs(RemoveArr) do
        if nil ~= v then
            RemoveUnit(v)
            DropAllItemUnit(v)
        end
    end
    local renma = CreateUnitAtLoc(GetOwningPlayer(unit), GetId("H027"), point, 270)
    anyBuildCompleteHandler(renma)
    Build_Cheak(renma, GetOwningPlayer(unit))
end