
local function Getdata(level)
    local damage = 1000
    if 1 == level then
        damage = 900
    elseif 2 == level then
        damage = 1100
    elseif 3 == level then
        damage = 1300
    elseif 4 == level then
        damage = 1500
    elseif 5 == level then
        damage = 1700
    elseif 6 == level then
        damage = 1900
    end
    return damage

end

function A343_Action(unit, skillTarLoc, skillID)
    local index = GetUnitUserData(unit)

    local loc = GetUnitLoc(unit)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 400, null)
    local defunit
    local unit_arr = {}
    local damage = Getdata(GetUnitAbilityLevel(unit, skillID))
    for _ in _loop_() do
        defunit = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, defunit)
        if(IsUnitOwnedByPlayer(defunit, Player(11)) and 0 < GetUnitState(defunit, UNIT_STATE_LIFE)) then 
            AddArrAny(unit_arr, defunit)
            SetMagicDamage( unit, defunit, damage )
        end
        if (nil == defunit) then break end
    end
    local skillID = 'T713'
    if GetUnitTypeId(unit) == GetId('G333') then
        skillID = 'T717'
    end

    local level = GetUnitAbilityLevel(unit, GetId('A343'))
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, 'T712', 1, 1.5, 'q001' )
    local temp_1 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), loc, 0, skillID, 1, 1.5, 'q001' )
    

    for i,v in pairs(unit_arr) do
        OrderToUnit( temp, "slow", v )
        OrderToUnit( temp_1, "shadowstrike", v )
    end
    GroupClear(unitG)
    DestroyGroup(unitG)   
    unit_arr = {}
end