local japi = require 'jass.japi'
A002_table = {}
function A002_Action( killUnit, deathUnit )
    local skillLv = GetUnitAbilityLevel(killUnit, GetId('A002'))
    local count = 0
    if(UnitIsHero(deathUnit)) then
        count = 10
    else
        count = 1
    end
    local index = IsInTable(killUnit, Tower_ALL)
    if(nil == A002_table[index])
    then
        A002_table[index] = count
    else
        local maxSoul = 0
        if(1 == skillLv)
        then
            maxSoul = 200
        elseif(2 == skillLv)
        then
            maxSoul = 250
        elseif(3 == skillLv)
        then
            maxSoul = 300
        elseif(4 == skillLv)
        then
            maxSoul = 350
        elseif(5 == skillLv)
        then
            maxSoul = 400
        elseif(6 == skillLv)
        then
            maxSoul = 500
        end
        if(Has_A_Item(killUnit)) then
            maxSoul = maxSoul * 2
        end
        if(maxSoul <= A002_table[index])
        then
            return
        end
        if(maxSoul < count + A002_table[index]) then
            count = maxSoul - A002_table[index]
        end
        A002_table[index] = A002_table[index] + count
    end
    local addCount = count * 3
    SetUnitState(killUnit, ConvertUnitState(0x13), GetUnitState(killUnit, ConvertUnitState(0x13)) + addCount)
    if(GetUnitTypeId(killUnit) == GetId('G053')) then
        local temp = CreateTempAndSetAbilityLv( GetOwningPlayer(killUnit), GetUnitLoc(deathUnit), 0, 'T136', 1, 1 )
        IssuePointOrderLoc( temp, "clusterrockets", GetUnitLoc(killUnit))
    end
    --SetUnitState(killUnit, ConvertUnitState(0x13), GetUnitState(killUnit, ConvertUnitState(0x13)) + 2)
    --japi.YDWESetUnitAbilityDataReal( killUnit, GetId('A002'), 1, 110, 12.00 )
    --japi.YDWESetUnitAbilityDataString( killUnit, GetId('A002'), 1, 215, "饭馆吃饭" )
end