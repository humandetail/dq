--霜之哀伤

local A396_BuffUnit = {}

function A396_AddBuff(atkUnit, tarUnit)
    local level = GetUnitAbilityLevel(atkUnit, GetId('A396'))
    if 0 >= level then return end
    if IsUnitType(tarUnit, UNIT_TYPE_DEAD) then return end
    local index = GetUnitUserData(tarUnit)
    if A396_BuffUnit[index] then
        if A396_BuffUnit[index] < level then
            A396_BuffUnit[index] = level
        end
    else
        A396_BuffUnit[index] = level
    end

    -- delayTimeRunFunc(function(i)
    --     A396_BuffUnit[i] = nil
    -- end, 2.5, {index})
end

function A396_Attack(atkUnit, tarUnit)
    local index = GetUnitUserData(tarUnit)
    if not A396_BuffUnit[index] then return end

    local level = A396_BuffUnit[index]
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(atkUnit), GetUnitLoc(atkUnit), 0, "T721", level, 0.5)
    SetUnitUserData(temp, GetUnitUserData(unit))
    IssueTargetOrder(temp, "bloodlust", atkUnit)
end


--魔霭诅咒

function A397_CDEnd(unit)
    if 0 >= GetUnitAbilityLevel(unit, GetId('A397')) then return end

    UnitAddAbility(unit, GetId("T722"))
    UnitMakeAbilityPermanent(unit, true, GetId("T722"))
end

function A397_Attack(atkUnit, tarUnit)
    if 0 >= GetUnitAbilityLevel(atkUnit, GetId('A397')) then return end
    if 0 >= GetUnitAbilityLevel(atkUnit, GetId('T722')) then return end

    delayTimeRunFunc(A397_CDEnd, 2, {atkUnit})
    UnitRemoveAbility(atkUnit, GetId('T722'))

    local atk = GetUnitState(atkUnit, ConvertUnitState(0x12)) + GetUnitState(atkUnit, ConvertUnitState(0x13))
    SetPhyDamage(atkUnit, tarUnit, atk * 5)
end
