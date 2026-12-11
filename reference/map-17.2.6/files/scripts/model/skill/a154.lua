local A154_DefUnit = {}
local A154_Timers = {}
function A154_Action(unit,defUnit)
    local player = GetOwningPlayer(unit)
    local defPlayer = GetOwningPlayer(defUnit)
    if(player ~= defPlayer)
    then
        if(Help_Arr[GetConvertedPlayerId(defPlayer)] == 1)
        then
            DisplayTextToPlayer(player, 0, 0, "|cffffffff您的队友拒绝了您的移形换位技能，输入-Help可以解锁帮助|r")
            DisplayTextToPlayer(defPlayer, 0, 0, "|cffffffff您拒绝了队友的移形换位技能，输入-Help可以解锁帮助|r")
            return
        else
            DisplayTextToPlayer(defPlayer, 0, 0, "|cffffffff队友的复仇之魂对你的英雄使用了移形换位技能，输入-Help可以禁止帮助|r")
        end
    end
    local timer = CreateTimer()
    local index = IsInTable(unit, Tower_ALL)
    A154_Timers[index] = timer
    A154_DefUnit[index] = defUnit
    TimerStart(timer, 0.1, false, A154_time_end)
end

function A154_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A154_Timers)
    local defUnit = A154_DefUnit[index]
    local unit = Tower_ALL[index]
    local point_Unit = GetUnitLoc(unit)
    SetUnitPositionLoc(unit, GetUnitLoc(defUnit))
    SetUnitPositionLoc(defUnit, point_Unit)

    DestroyTimer(timer)
    A154_Timers[index] = nil
    A154_DefUnit[index] = nil
end
