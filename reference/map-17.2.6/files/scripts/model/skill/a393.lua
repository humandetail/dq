A393_TempArr = {}

local japi = require "jass.japi"

--先祖之魂 牛头人酋长
function A393_Action(unit, skillTarLoc)
    local index = GetUnitUserData(unit)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local UnitId = GetId("b239")
    if GetUnitTypeId(unit) == GetId('G336') then
        UnitId = GetId("b240")
    end
    -- local point = GetUnitLoc(unit)
    if nil == A393_TempArr[index] then
        A393_Remove(unit)
    end

    local temp = CreateUnitAtLoc(GetOwningPlayer(unit), UnitId, skillTarLoc, 270)
    UnitApplyTimedLife(temp, GetId("B289"), 10)

    SetUnitUserData(temp, index)
    SetUnitVertexColor(temp, 135,255,100,150)

    --同步技能
    local level = GetUnitAbilityLevel(unit, GetId("A390"))
    if 0 < level then
        UnitAddAbility(temp, GetId("A390"))
        SetUnitAbilityLevel(temp, GetId("A390"), level)
        UnitMakeAbilityPermanent( temp, true, GetId("A390") )
    end
    level = GetUnitAbilityLevel(unit, GetId("A391"))
    if 0 < level then
        UnitAddAbility(temp, GetId("A391"))
        SetUnitAbilityLevel(temp, GetId("A391"), level)
        UnitMakeAbilityPermanent( temp, true, GetId("A391"))
        A391_Study(temp)
    end
    level = GetUnitAbilityLevel(unit, GetId("A392"))
    if 0 < level then
        UnitAddAbility(temp, GetId("A392"))
        SetUnitAbilityLevel(temp, GetId("A392"), level)
        UnitMakeAbilityPermanent( temp, true, GetId("A392"))
    end
    
    A393_TempArr[index] = temp
    if TxShow then
        CreateEffAtLoc("t_az_akasha(2)_b.mdx", GetUnitLoc(temp), 1, 2)
    end

    delayTimeRunFunc(function(unitObj)
        A390_Action(unitObj)
        SetUnitAnimation(unitObj, "Spell,Slam")
    end, 0.5, {temp})
    delayTimeRunFunc(function(unitObj)
        local unitG = CreateGroup()
        local tarUnit
        local loc
        GroupEnumUnitsInRange(unitG, GetUnitX(unitObj), GetUnitY(unitObj), 1200, nil)
        for _ in _loop_() do
            tarUnit = FirstOfGroup(unitG)
            if nil == tarUnit then break end
            GroupRemoveUnit(unitG, tarUnit)
            if (0 < GetUnitState(tarUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(tarUnit, Player(11))) then
                loc = GetUnitLoc(tarUnit)
                break
            end
        end
        GroupClear(unitG)
        DestroyGroup(unitG)
        if nil == loc then return end
        A392_Action(unitObj, loc)

        SetUnitAnimation(unitObj, "Attack")
    end, 1.5, {temp})
end

function A393_Remove(unit)
    local index = GetUnitUserData(unit)
    if nil ~= A393_TempArr[index] then
        local unit = A393_TempArr[index]
        SetUnitAnimation(unit, "Death")
        if TxShow then
            CreateEffAtLoc("t_az_akasha(2)_b.mdx", GetUnitLoc(unit), 1, 2)
        end
        RemoveUnit(unit)
        A393_TempArr[index] = nil
    end
end