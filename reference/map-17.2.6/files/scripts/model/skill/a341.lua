
A341_Num = {}
local A341_temp = {}
local A341_temp_2 = {}

function Up_A341_Num(unit, index, num)
    local temp = A341_temp[index]
    local unitLoc = GetUnitLoc(unit)
    --取整数
    local tensNum = math.modf(num/10)
    --取余数
    local singleNum = math.fmod(num,10)
    if(nil == temp) then
        temp = CreateUnitAtLoc(GetOwningPlayer(unit), GetId('q048'), unitLoc, 0)
    end
    SetUnitPositionLoc(temp, unitLoc)
    SetUnitAnimationByIndex( temp,singleNum)
    A341_temp[index] = temp

    temp = A341_temp_2[index]
    if(nil == temp) then
        temp = CreateUnitAtLoc(GetOwningPlayer(unit), GetId('q049'), unitLoc, 0)
    end
    SetUnitPositionLoc(temp, unitLoc)
    SetUnitAnimationByIndex( temp,tensNum)
    A341_temp_2[index] = temp

end

local function A341_GetDamage(level)
    local damage = 500
    if(1 == level) then
        damage = 500
    elseif (2 == level) then
        damage = 800
    elseif (3 == level) then
        damage = 1100
    elseif (4 == level) then
        damage = 1400
    elseif (5 == level) then
        damage = 1700
    elseif (6 == level) then
        damage = 2000
    end
    return damage
end


function A341_Action(unit, skillID)
    local index = GetUnitUserData(unit)
    if nil == A341_Num[index] then
        A341_Num[index] = 0
    end
    local loc = GetUnitLoc(unit)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    --CreateEffAtLoc("F108.mdx", loc, 2, 2) 
   -- CreateEffByUnit("Abilities\\Spells\\Undead\\ReplenishMana\\ReplenishManaCaster.mdl", unit, "origin", 2)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 900, null)
    local defunit
    local unit_arr = {}
    local num = 0
    local level = GetUnitAbilityLevel(unit, skillID)
    local damage = A341_GetDamage(level)
    for _ in _loop_() do
        defunit = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, defunit)
        if(IsUnitOwnedByPlayer(defunit, Player(11)) and 0 < GetUnitState(defunit, UNIT_STATE_LIFE)) then 
            unit_arr[num] = defunit 
            SetMagicDamage( unit, defunit, damage )
           -- CreateEffByUnit("Abilities\\Spells\\Undead\\ReplenishMana\\ReplenishManaCaster.mdl", defunit, "origin", 2)
            if UnitIsHero(defunit) then
                num = num + 5
                if 30 >= GetRandomInt(1, 100) then
                    num = num + 5
                    CreateTextTagByUnit("【痛苦】x2", 0.025, defunit)
                end
            else
                num = num + 1
                if 30 >= GetRandomInt(1, 100) then
                    num = num + 1
                    CreateTextTagByUnit("【痛苦】x2", 0.025, defunit)
                end
            end
        end
        if (nil == defunit) then break end
    end

    num = math.floor(num/(7 - level))
    if num > A341_Num[index] then
        A341_Num[index] = num
        Up_A341_Num(unit, index, num)
    else
        local temp = A341_temp[index]
        local temp_1 = A341_temp_2[index]
        if nil ~= temp and nil ~= temp_1 then
            local unitLoc = GetUnitLoc(unit)
            SetUnitPositionLoc(temp, unitLoc)
            SetUnitPositionLoc(temp_1, unitLoc)
        end  

    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end


function A341_Dead(unit)
    local index = GetUnitUserData(unit)
    local temp1 = A341_temp[index]
    local temp2 = A341_temp_2[index]
    UnitApplyTimedLife(temp1, GetId("BHwe"), 0.1)
    UnitApplyTimedLife(temp2, GetId("BHwe"), 0.1)
    A341_temp[index] = nil
    A341_temp_2[index] = nil

end
