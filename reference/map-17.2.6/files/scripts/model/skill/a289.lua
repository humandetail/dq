local A289_Def_Arr = {}
 
local function A289_SetDamage(index, damage)
    local unit = Tower_ALL[index]
    local defArr = A289_Def_Arr[index]
    for i,v in pairs(defArr) do
        SetRealDamage(unit, v, damage)
    end
    A289_Def_Arr[index] = nil
end

local function A289_Second_Damage(loc_x, loc_y, index, damage)
    local unit = Tower_ALL[index]
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
    local DefUnit
    A289_Def_Arr[index] = {}
    for _ in _loop_() do
        DefUnit = FirstOfGroup(unitG)
        if (nil == DefUnit) then break end
        GroupRemoveUnit(unitG, DefUnit)
        if IsUnitOwnedByPlayer(DefUnit, Player(11)) and 0 < GetUnitState(DefUnit, UNIT_STATE_LIFE) and IsUnitVisible(DefUnit, GetOwningPlayer(unit)) then 
            if(true == TxShow and GetUnitTypeId(unit) == GetId('G108')) then
                CreateEffByUnit("H037.mdx", DefUnit, "origin", 1, 1)
            elseif(true == TxShow and GetUnitTypeId(unit) == GetId('H069')) then
                CreateEffByUnit("Abilities\\Spells\\NightElf\\Starfall\\StarfallTarget.mdl", DefUnit, "origin", 1, 1)
            end
            AddArrAny(A289_Def_Arr[index],DefUnit)
        end
    end
    delayTimeRunFunc( A289_SetDamage, 1, {index, damage})
    GroupClear(unitG)
    DestroyGroup(unitG)
end

function A289_Action(unit)
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)

    local level = GetUnitAbilityLevel(unit, GetId('A289'))
    local atkSpeed = GetUnitState(unit, ConvertUnitState(0x51))
    local HeroAgi = GetHeroAgi(unit, true)
    if( 4 < atkSpeed)then
        atkSpeed = 4
    end
    local damage = HeroAgi * atkSpeed * (2 + level) + level * 500
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G108')) then
        CreateEffByUnit("H036.mdx", unit, "overhand", 1, 1)
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('H069')) then
        CreateEffByUnit("Abilities\\Spells\\NightElf\\Starfall\\StarfallCaster.mdl", unit, "overhand", 1, 1)
    end
    A289_Def_Arr[index] = {}
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
    local DefUnit
    for _ in _loop_() do
        DefUnit = FirstOfGroup(unitG)
        if (nil == DefUnit) then break end
        GroupRemoveUnit(unitG, DefUnit)
        if IsUnitOwnedByPlayer(DefUnit, Player(11)) and 0 < GetUnitState(DefUnit, UNIT_STATE_LIFE) and IsUnitVisible(DefUnit, GetOwningPlayer(unit)) then 
            if(true == TxShow and GetUnitTypeId(unit) == GetId('G108')) then
                CreateEffByUnit("H037.mdx", DefUnit, "origin", 1, 1)
            elseif(true == TxShow and GetUnitTypeId(unit) == GetId('H069')) then
                CreateEffByUnit("Abilities\\Spells\\NightElf\\Starfall\\StarfallTarget.mdl", DefUnit, "origin", 1, 1)
            end
            AddArrAny(A289_Def_Arr[index],DefUnit)
        end
    end
    delayTimeRunFunc( A289_SetDamage, 1, {index, damage})
    GroupClear(unitG)
    DestroyGroup(unitG)

    delayTimeRunFunc( A289_Second_Damage, 1.1, {loc_x, loc_y, index, damage})
end