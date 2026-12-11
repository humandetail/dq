local A235_unit = {}
local A235_Timer = {}
local A235_Count = {}
local A235_Aggressivity = {}

local function A235_time_end()
    local timer = GetExpiredTimer()
    local key = IsInTable(timer, A235_Timer)
    local unit = Tower_ALL[A235_unit[key]]
    if(nil ~= unit) then
        SetUnitState(unit, ConvertUnitState(0x13), GetUnitState(unit, ConvertUnitState(0x13)) - A235_Count[key])
    end
    DestroyTimer(timer)
    A235_unit[key] = nil
    A235_Timer[key] = nil
    A235_Count[key] = nil
end

function A235_Action(deathUnit)
    if true ~= IsUnitOwnedByPlayer(deathUnit, Player(11)) then
        return
    end
    local loc_x = GetUnitX(deathUnit)
    local loc_y = GetUnitY(deathUnit)
    local unitG = CreateGroup()
    local unit
    local Atk
    local index
    local level
    local timer
    local key
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if (0 < GetUnitAbilityLevel(unit, GetId('A235')) and 0 < GetUnitState(unit,UNIT_STATE_LIFE)) then
            index = IsInTable(unit, Tower_ALL)
            level = GetUnitAbilityLevel(unit, GetId('A235'))
            if(1 == level) then
                Atk = 5
            elseif (2 == level) then
                Atk = 10
            elseif (3 == level) then
                Atk = 15
            elseif (4 == level) then
                Atk = 25
            elseif (5 == level) then
                Atk = 35
            elseif (6 == level) then
                Atk = 50
            end
            if 0 ~= Game_Mode then
                Atk = Atk * 2
            end
            if(nil == A235_Aggressivity[index])then
                A235_Aggressivity[index] = 0
            end
            A235_Aggressivity[index] = A235_Aggressivity[index] + 2
            if(3000 < A235_Aggressivity[index])then
                SetUnitState(unit, ConvertUnitState(0x13), GetUnitState(unit, ConvertUnitState(0x13)) + Atk)
            else
                SetUnitState(unit, ConvertUnitState(0x13), GetUnitState(unit, ConvertUnitState(0x13)) + Atk + 2)
            end
            timer = CreateTimer()
            TimerStart(timer, 20, false, A235_time_end)
            key = AddArrAny(A235_Timer, timer)
            A235_Count[key] = Atk
            A235_unit[key] = index
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end