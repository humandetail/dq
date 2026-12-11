local japi = require 'jass.japi'
local A048_Count = {}
--local A048_Temp = {}
function A048_Action(killUnit )
    local index = IsInTable(killUnit, Tower_ALL)
    if(nil == A048_Count[index]) then
        A048_Count[index] = 0
        --A048_Temp[index] = 0
    end
    --A048_Temp[index] = A048_Temp[index] + 1
    -- if(2 > A048_Temp[index]) then
    --     return
    -- end
    --A048_Temp[index] = 0
    local count = 1

    local level = GetUnitAbilityLevel(killUnit, GetId('A048'))
    local maxCount = 0
    if(1 == level) then
        maxCount = 400
    elseif (2 == level) then
        maxCount = 600
    elseif (3 == level) then
        maxCount = 800
    elseif (4 == level) then
        maxCount = 1000
    elseif (5 == level) then
        maxCount = 1200
    elseif (6 == level) then
        maxCount = 1400
    end
    if(Has_A_Item(killUnit)) then
        maxCount = maxCount + 400
    end
    if(maxCount < A048_Count[index] + count) then
        return
    end
    A048_Count[index] = A048_Count[index] + count
    SetHeroInt( killUnit, GetHeroInt(killUnit, false) + count, true )
end