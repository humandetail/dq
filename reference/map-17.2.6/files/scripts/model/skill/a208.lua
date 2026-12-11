local A208_Units = {} --敌人组
local A208_damage = {} --每秒伤害

local function A208_End(index)
    local UnitG = A208_Units[index]
    if nil ~= UnitG then
        for i, data in pairs(UnitG) do
            if nil ~= data[3] then
                DestroyEffect(data[3])
            end
        end
    end
    A208_Units[index] = nil
    A208_damage[index] = nil
end

local function A208_SetDamage(index)
    local damage = A208_damage[index]
    local unit = Tower_ALL[index]
    if nil == unit then
        return
    end
    local UnitG = A208_Units[index]
    if nil == UnitG then
        return
    end
    local TotalInjury
    local life = 0
    local curLife = 0
    local defUnit
    for i, data in pairs(UnitG) do
        defUnit = data[1]
        life = data[2]
        Eff = data[3]
        curLife = GetUnitState(defUnit, UNIT_STATE_LIFE)
        data[2] = curLife
        if curLife < life then
            TotalInjury = (life - curLife) * damage
            SetMagicDamage(unit, defUnit, TotalInjury)
            DestroyEffect(data[3])
            data[3] = CreateEffByUnit("netherinferno.mdx", defUnit, "overhead", 8)
        end
    end
end

function A208_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local level = GetUnitAbilityLevel(unit,GetId('A208'))
    local damage = 0
    if 1 == level then
        damage = 0.1
    elseif 2 == level then
        damage = 0.12
    elseif 3 == level then
        damage = 0.14
    elseif 4 == level then 
        damage = 0.16
    elseif 5 == level then
        damage = 0.18
    elseif 6 == level then
        damage = 0.2
    end
    if nil ~= A208_Units[index] then
        A208_End(index)
    end
    A208_Units[index] = {}
    local UnitG = CreateGroup()
    local defUnitArr = {}
    local defUnit
    GroupEnumUnitsInRange(UnitG, loc_x, loc_y, 400, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(UnitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(UnitG, defUnit)
        defUnitArr = {}
        --判断是敌人且  生命大于0不是尸体
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            defUnitArr[1] = defUnit
            defUnitArr[2] = GetUnitState(defUnit,UNIT_STATE_LIFE)
            defUnitArr[3] = CreateEffByUnit("netherinferno.mdx", defUnit, "overhead", 8)
            AddArrAny(A208_Units[index], defUnitArr)
        end
    end
    GroupClear(UnitG)
    DestroyGroup(UnitG)

    A208_damage[index] = damage
    delayTimeRunFunc( A208_SetDamage, 4, {index})
    delayTimeRunFunc( A208_SetDamage, 8, {index})
    delayTimeRunFunc( A208_End, 8, {index})
end