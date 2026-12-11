function S716_Action(unit)
    local player = GetOwningPlayer(unit)
    local playerID = GetPlayerId(player)
    local GRranking = DZAPI_GetPlayerRk(playerID)
    if(0 == GRranking or "" == GRranking or nil == GRranking)then
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621您还未进入排行榜，无法显示排行奖励。|r")
        UnitRemoveAbility( unit, GetId('S716'))
        return
    end
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local x = 0
    local y = 0
    if(0 == playerID)then
        x = 400
        y = 700
    elseif(1 == playerID)then
        x = 750
        y = -400
    elseif(2 == playerID)then
        x = -400
        y = -800
    elseif(3 == playerID)then
        x = -750
        y = 400
    end
    --显示数字的计算
    local tensNum = math.fmod(math.modf(GRranking/10),10)
    local singleNum = math.fmod(GRranking,10)
    --使整十的数字个位数显示“十”
    if(10 * tensNum == GRranking)then
        singleNum = 10
    end
    --使11到19的十位数显示“十”
    if(10 < GRranking and 20 > GRranking)then
        tensNum = 10
    end
    if(1 <= GRranking and 99 >= GRranking)then
        local temp1 = CreateUnit( GetOwningPlayer(unit), GetId('q065'), loc_x+x, loc_y+100+y, 0)
        local temp2 = CreateUnit( GetOwningPlayer(unit), GetId('q068'), loc_x+x, loc_y+80+y, 0)
        local temp3 = CreateUnit( GetOwningPlayer(unit), GetId('q067'), loc_x, loc_y, 0)
        SetUnitAnimationByIndex(temp3,singleNum-1)
        SetUnitPosition(temp3, loc_x+x+5, loc_y+y-50)
    end
    if(1 <= GRranking and 10 >= GRranking)then
        local temp4 = CreateUnit( GetOwningPlayer(unit), GetId('q066'), loc_x, loc_y, 0)
        SetUnitAnimationByIndex(temp4,0)
        SetUnitPosition(temp4, loc_x-145+x, loc_y+y-30)
    elseif(10 < GRranking and 99 >= GRranking )then
        local temp4 = CreateUnit( GetOwningPlayer(unit), GetId('q067'), loc_x, loc_y, 0)
        SetUnitAnimationByIndex(temp4,tensNum-1)
        SetUnitPosition(temp4, loc_x-125+x, loc_y+y-50)
    else
        DisplayTextToPlayer(player, 0, 0, "|cffEE7621您还未进入排行榜，无法显示排行奖励。|r")
    end
    UnitRemoveAbility( unit, GetId('S716'))
end