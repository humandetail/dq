local A201_Number = {}
local A201_Timer = {}
local A201_TarLoc = {}
local A201_units = {}
local function A201_Clear(index)
    local timer = A201_Timer[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    A201_Number[index] = nil
    A201_Timer[index] = nil
    A201_units[index] = nil
    A201_TarLoc[index] = nil
end

local function A201_SetLoc(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local number = A201_Number[index]
    local unit_x
    local unit_y
    for i,defUnit in pairs(A201_units[index]) do
        unit_x = GetUnitX(defUnit)
        unit_y = GetUnitY(defUnit)
        SetUnitX(defUnit,unit_x + (loc_x - unit_x) / 60 * number)
        SetUnitY(defUnit,unit_y + (loc_y - unit_y) / 60 * number)
    end
end

local function A201_loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A201_Timer)
    local number = A201_Number[index]
    local TarLoc = A201_TarLoc[index]
    local unit = Tower_ALL[index]
    if(nil == unit or 26 <= number) then
        if nil ~= unit then
            local level = GetUnitAbilityLevel(unit,GetId("A201"))
            local damage = 400 + 200 * level
            for i,defUnit in pairs(A201_units[index]) do
                SetMagicDamage(unit, defUnit, damage) 
            end
        end
        A201_Clear(index)
        return
    end
    A201_SetLoc(unit,TarLoc)
    A201_Number[index] = number + 1
end

function A201_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    A201_Clear(index)
    A201_units[index] = {}
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local level = GetUnitAbilityLevel(unit,GetId("A201"))
    local range = 0
    if 1 == level then
        range = 400
    elseif 2 == level then
        range = 410
    elseif 3 == level then
        range = 420
    elseif 4 == level then
        range = 430
    elseif 5 == level then
        range = 440
    elseif 6 == level then
        range = 450
    end
    if 0 == range then
        return
    end
    local unitG = CreateGroup()
    local defUnit
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T228', 1, 1 )  
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, range, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        --判断是敌人且  生命大于0不是尸体
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            IssueTargetOrder(temp, "thunderbolt", defUnit)
            AddArrAny(A201_units[index], defUnit)
        end
    end
    A201_TarLoc[index] = skillTarLoc
    A201_Number[index] = 1
    local timer = CreateTimer()
    A201_Timer[index] = timer
    TimerStart(timer,0.02,true,A201_loop)
    CreateEffAtLoc("staraura.mdx", skillTarLoc, 2,3)
    GroupClear(unitG)
    DestroyGroup(unitG) 
end