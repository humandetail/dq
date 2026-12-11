A339_Arr = {}


function A339_Action(unit, skillTarLoc)
    local index = GetUnitUserData(unit)
    if nil == A339_Arr[index] then
        A339_Arr[index] = {}
    end
    if 7 <= GetArrRealLen(A339_Arr[index]) then
        return
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, 'T348', 0, 0,"q339" )
    SetUnitUserData(temp, index)
    UnitAddAbility(temp, GetId("Avul"))
    AddArrAny(A339_Arr[index], temp)
end

local function Get_Damage(level)
    local damage = 1000
    if 1 == level then
        damage = 1000
    elseif 2 == level then
        damage = 2000
    elseif 3 == level then
        damage = 3000
    elseif 4 == level then
        damage = 4000
    elseif 5 == level then
        damage = 5000
    elseif 6 == level then
        damage = 6000
    end
    return damage

end

function A339_Damage(unit)
    local index = GetUnitUserData(unit)
    local realAtker = Tower_ALL[index]
    if nil == index or nil == realAtker then return end
    if -1 ~= IsInTable(unit, A339_Arr[index]) then
        A339_Arr[index][IsInTable(unit, A339_Arr[index])] = nil
        local level = GetUnitAbilityLevel(realAtker, GetId('A339'))
        local damage = Get_Damage(level) + (GetHeroInt(realAtker,true) * (level+ 2) )
        local loc = GetUnitLoc(unit)
        local loc_x = GetLocationX(loc)
        local loc_y = GetLocationY(loc)
        SetMagicDamagePoint( realAtker,0,1200,loc_x,loc_y,damage )
    
        UnitRemoveAbility(unit, GetId('Avul'))
        KillUnit(unit)
    end

end

function A340_Action(unit)
    local index = GetUnitUserData(unit)
    if nil ~= index and nil ~= A339_Arr[index] then
        for i,v in pairs(A339_Arr[index]) do
            A339_Damage(v)
        end
    end
end