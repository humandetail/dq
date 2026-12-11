function A061_Action(skillTarLoc)
    local unit = GetTriggerUnit()
    local skillID = GetSpellAbilityId()
    local index = IsInTable(unit, Tower_ALL)
    local point = GetUnitLoc(unit)
    local defUnit
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local tempSkill = 'T055'
    local scale = 1
    local level = 0
    if(0 < GetUnitAbilityLevel(unit, GetId('A061')))then
        level = GetUnitAbilityLevel(unit, GetId('A061'))
    elseif(0 < GetUnitAbilityLevel(unit, GetId('A119'))) then
        level = GetUnitAbilityLevel(unit, GetId('A119'))
        tempSkill = 'T129'
        scale = 0.6
    elseif(0 < GetUnitAbilityLevel(unit, GetId('A128'))) then
        level = GetUnitAbilityLevel(unit, GetId('A128'))
        tempSkill = 'T148'
        scale = 1.0
    end
    if(0 == level) then
        return
    end
    --创建一个单元组
    local unitG = CreateGroup()
    --把目标区域的单位放入这个单元组
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 400, null)
    local temp1 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempSkill, level, 1 )
    SetUnitUserData(temp1, IsInTable(unit, Tower_ALL))  
    SetUnitScale(temp1,scale,scale,scale )
    local temp2 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T221', 1, 1 )
    --遍历这个单元组
    for _ in _loop_() do
        --使用单元组的第一个
        defUnit = FirstOfGroup(unitG)
        --不满足条件就么了
        if (nil == defUnit) then break end
        --已经用完的移出单元组
        GroupRemoveUnit(unitG, defUnit)
        --IsUnitOwnedByPlayer鉴定True则是敌人 反之则是友军 且不是目标
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) == true and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            IssueTargetOrder( temp1, "thunderbolt", defUnit )
            IssueTargetOrder( temp2, "slow", defUnit )
        end
    end
    --清空和删掉单元组
    GroupClear(unitG)
    DestroyGroup(unitG)  
end

