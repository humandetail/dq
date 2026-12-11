local japi = require "jass.japi"
--弹跳次数
local A207_Number = {}

local function SpellToDefUnit(unit, defUnit, loc)
    local index = GetUnitUserData(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), loc, 0, 'T231', 1, 1,"q052")
    SetUnitUserData(temp, index)
    IssueTargetOrder(temp, "thunderbolt", defUnit)
end

function A207_Action(unit,defUnit)
    local index = GetUnitUserData(unit)
    A207_Number[index] = 1
    local loc = GetUnitLoc(unit)
    SpellToDefUnit(unit, defUnit, loc)
end

local function A207_End(index)
    A207_Number[index] = nil
end

function A207_Eff(unit,defUnit)
    japi.EXSetEventDamage(0)
    local level = GetUnitAbilityLevel(unit,GetId('A207'))
    local point = GetUnitLoc(defUnit)
    local index = GetUnitUserData(unit)
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local Frequency = A207_Number[index]
    local number = 0
    local damage = 0
    local temp
    if 1 == level then 
        damage = 200
        number = 4
    elseif 2 == level then
        damage = 600
        number = 6
    elseif 3 == level then
        damage = 1000
        number = 8
    elseif 4 == level then 
        damage = 1400
        number = 10
    elseif 5 == level then
        damage = 1800
        number = 12
    elseif 6 == level then
        damage = 2200
        number = 14
    end
    if(Has_A_Item(unit)) then
        number = number + 2
    end
    SetMagicDamage(unit, defUnit, damage)
    if nil == Frequency then
        Frequency = 0
    end
    Frequency = Frequency + 1
    A207_Number[index] = Frequency
    if Frequency >= number or nil == unit then
        A207_End(index)
        return
    end

    local unitTarg
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    for _ in _loop_() do
        unitTarg = FirstOfGroup(unitG)
        if (nil == unitTarg) then
            A207_End(index)
            break 
        end
        GroupRemoveUnit(unitG, unitTarg)
        if(defUnit ~= unitTarg and IsUnitOwnedByPlayer(unitTarg, Player(11)) and GetUnitState(unitTarg, UNIT_STATE_LIFE) > 0) then
            SpellToDefUnit(unit, unitTarg, point)
            break
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end