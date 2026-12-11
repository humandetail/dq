local A109_Timer = {}
local A109_addMoney = {}
function A109_Action( unit )
    local index = IsInTable(unit, Tower_ALL)
    local timer = A109_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 5, false, A109_Time_Over)
    A109_Timer[index] = timer
    local level = GetUnitAbilityLevel(unit, GetId('A109'))
    if(A109_addMoney[index] == nil)then
        --起点从1改成等级的3倍。
        A109_addMoney[index] = level * 3
    end
    
    local addMax = 1
    if(1 == level) then
        addMax = 5
    elseif(2 == level) then 
        addMax = 10
    elseif(3 == level) then
        addMax = 20
    elseif(4 == level) then
        addMax = 35
    elseif(5 == level) then
        addMax = 55
    elseif(6 == level) then
        addMax = 80
    end
    if(GetUnitAbilityLevel(unit, GetId('B102')) > 0) then
        local buffLv = GetUnitAbilityLevel(unit, GetId('A110'))
        addMax = addMax + buffLv*2
    end
    -- 无尽上限为10
    if (1 == Game_Mode) then
        addMax = 10
    end
    local addMoney
    if(A109_addMoney[index] < addMax) then
        A109_addMoney[index] = A109_addMoney[index] + 1
        addMoney = A109_addMoney[index]
    else
        addMoney = addMax
    end
    --addMoney = math.floor( addMoney )
    CreateTextByUnit("+ "..addMoney, 0.025, unit, 1, 255, 204, 0)
    --地精的贪婪所得的金币统计
    local player = GetOwningPlayer(unit)
    UpDate_GetGold_Arr(GetPlayerId(player),"地精的贪婪",GetUnitName(unit),addMoney)
    SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(GetOwningPlayer(unit), PLAYER_STATE_RESOURCE_GOLD) + addMoney )
end

function A109_Time_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A109_Timer)
    DestroyTimer(timer)
    A109_Timer[index] = nil
    A109_addMoney[index] = nil
end

function A109_Study(unit)
    local addMoney = cur_monLv * 80
    local player = GetOwningPlayer(unit)
    CreateTextByUnit("贪婪额外获得金币 + "..addMoney, 0.025, unit, 1, 255, 204, 0)
    --地精的贪婪所得的金币统计
    UpDate_GetGold_Arr(GetPlayerId(player),"地精的贪婪",GetUnitName(unit),addMoney)
    SetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(GetOwningPlayer(unit), PLAYER_STATE_RESOURCE_GOLD) + addMoney )
end