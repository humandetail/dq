A337_NumArr = {}


function A337_Action(unit, skillTarLoc)
    local index = GetUnitUserData(unit)
    if nil == A337_NumArr[index] then
        A337_NumArr[index] = {}
    end
    if 10 <= GetArrRealLen(A337_NumArr[index]) then
        return
    end

    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, 'T349', 0, 0,"q337" )
    SetUnitUserData(temp, index)
    AddArrAny(A337_NumArr[index], temp)

end

local function GetData(level)
    local damage = 1000
    if 1 == level then
        damage = 1000
    elseif 2 == level then
        damage = 1200
    elseif 3 == level then
        damage = 1400
    elseif 4 == level then
        damage = 1600
    elseif 5 == level then
        damage = 1800
    elseif 6 == level then
        damage = 2000
    end
    return damage

end

function A337_damage(unit, defUnit)
    if nil == unit or nil == defUnit then return end
    local index = GetUnitUserData(unit)
    local realAtker = Tower_ALL[index]
    local damage = GetData(GetUnitAbilityLevel(realAtker, GetId('A337')))
    SetMagicDamage( realAtker, defUnit, damage )
    if -1 ~= IsInTable(unit, A337_NumArr[index]) then
        A337_NumArr[index][IsInTable(unit, A337_NumArr[index])] = nil
    end
end

function H077_Dead(unit)
    local index = GetUnitUserData(unit)
    if nil ~= A337_NumArr[index] then
        for i, v in ipairs(A337_NumArr[index]) do
            KillUnit(v)
            A337_NumArr[index][i] = nil
        end
        A337_NumArr[index] = nil
    end

    if nil ~= A339_Arr[index] then
        for i, v in ipairs(A339_Arr[index]) do
            A339_Damage(v)
        end
        A339_Arr[index] = nil
    end
end
