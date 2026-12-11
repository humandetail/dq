local Change_Arr = {
    --狂暴洗劫者            老突破          新突破
    [GetId('g176')] = {GetId("P004"),GetId("P504")},
    [GetId('g194')] = {GetId("P012"),GetId("P512")},
    [GetId('g189')] = {GetId("P001"),GetId("P501")},
}

--N R换皮肤的时候会进来换突破
function Check_Skill(unit_input)
    local input_unit = GetUnitTypeId(unit_input)
    if  nil == input_unit or nil == Change_Arr[input_unit] then return end

        local unitG = CreateGroup()
        GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
        local unit
        for _ in _loop_() do
            unit = FirstOfGroup(unitG)
            GroupRemoveUnit(unitG, unit)
            if IsUnitOwnedByPlayer(unit, GetOwningPlayer(unit_input)) and 0 < GetUnitAbilityLevel(unit, Change_Arr[input_unit][1]) then 
                UnitRemoveAbility(unit, Change_Arr[input_unit][1])  
                UnitAddAbility( unit, Change_Arr[input_unit][2] )
                SetUnitAbilityLevel(unit, Change_Arr[input_unit][2], 1)
                UnitMakeAbilityPermanent( unit, true, Change_Arr[input_unit][2] )
               -- break
            end
            if (nil == unit) then break end
        end
        GroupClear(unitG)
        DestroyGroup(unitG)

end

--N R拆掉了把突破还回去
function Check_Skill_End(unit_input)
    local input_unit = GetUnitTypeId(unit_input)
    if  nil == input_unit  or nil == Change_Arr[input_unit] then return end

        local unitG = CreateGroup()
        GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
        local unit
        local flag = 0
        for _ in _loop_() do
            unit = FirstOfGroup(unitG)
            GroupRemoveUnit(unitG, unit)
            if IsUnitOwnedByPlayer(unit, GetOwningPlayer(unit_input)) and input_unit == GetUnitTypeId(unit) then 
                flag = flag + 1
            end
            if (nil == unit) then break end
        end
        GroupClear(unitG)
        DestroyGroup(unitG)
        if 1 < flag then
            return
        end
        unitG = CreateGroup()
        GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
        for _ in _loop_() do
            unit = FirstOfGroup(unitG)
            GroupRemoveUnit(unitG, unit)
            if IsUnitOwnedByPlayer(unit, GetOwningPlayer(unit_input)) and 0 < GetUnitAbilityLevel(unit, Change_Arr[input_unit][2]) then 
                UnitRemoveAbility(unit, Change_Arr[input_unit][2])  
                UnitAddAbility( unit, Change_Arr[input_unit][1] )
                SetUnitAbilityLevel(unit, Change_Arr[input_unit][1], 1)
                UnitMakeAbilityPermanent( unit, true, Change_Arr[input_unit][1] )
            end
            if (nil == unit) then break end
        end
        GroupClear(unitG)
        DestroyGroup(unitG)

end

--新建带突破单位判断下场上有没有带皮肤的n r 卡，有的话在判断跟自己一样吗，一样就改，不一样没事
function Build_Cheak(unit_input, player)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, unit)
        if IsUnitOwnedByPlayer(unit, player) and nil ~= Change_Arr[GetUnitTypeId(unit)] and 0 < GetUnitAbilityLevel(unit_input, Change_Arr[GetUnitTypeId(unit)][1]) then 
            UnitRemoveAbility(unit_input, Change_Arr[GetUnitTypeId(unit)][1])  
            UnitAddAbility( unit_input, Change_Arr[GetUnitTypeId(unit)][2] )
            SetUnitAbilityLevel(unit_input, Change_Arr[GetUnitTypeId(unit)][2], 1)
            UnitMakeAbilityPermanent( unit_input, true, Change_Arr[GetUnitTypeId(unit)][2] )
            --break
        end
        if (nil == unit) then break end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end